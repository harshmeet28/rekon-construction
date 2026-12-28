using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web;
using System.Web.UI;
using MyApplication01.Classes.Repository;

namespace MyApplication01.Classes
{
    public static class RoleSecurity
    {
        private static readonly string ConnectionString =
            ConfigurationManager.ConnectionStrings["Rekcon"].ConnectionString;

        public static string GetDatabaseRole(int userId)
        {
            using (SqlConnection con = new SqlConnection(ConnectionString))
            using (SqlCommand cmd = new SqlCommand(
                @"SELECT Role FROM dbo.Users
                  WHERE UserId = @UserId AND IsActive = 1", con))
            {
                cmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
                con.Open();
                object result = cmd.ExecuteScalar();
                return result == null || result == DBNull.Value ? null : result.ToString();
            }
        }

        public static int RequireLogin(System.Web.UI.Control control)
        {
            Page page = control as Page;
            if (page == null)
            {
                page = control.Page;
            }
            if (page.Session["IsAuthenticated"] == null ||
                !(page.Session["IsAuthenticated"] is bool) ||
                !(bool)page.Session["IsAuthenticated"] ||
                page.Session["LoginUserId"] == null)
            {
                page.Response.Redirect("~/UserLogin.aspx", true);
                return 0;
            }

            int userId;
            if (!int.TryParse(Convert.ToString(page.Session["LoginUserId"]), out userId))
            {
                page.Session.Clear();
                page.Session.Abandon();
                page.Response.Redirect("~/UserLogin.aspx", true);
                return 0;
            }

            string databaseRole = GetDatabaseRole(userId);
            if (String.IsNullOrEmpty(databaseRole))
            {
                page.Session.Clear();
                page.Session.Abandon();
                page.Response.Redirect("~/UserLogin.aspx", true);
                return 0;
            }

            // Always replace the session role with the database value.
            page.Session["LoginRole"] = databaseRole;
            return userId;
        }

        public static bool RequireRole(Page page, string requiredRole)
        {
            int userId = RequireLogin(page);
            if (userId == 0) return false;

            string actualRole = GetDatabaseRole(userId);
            if (!String.Equals(actualRole, requiredRole, StringComparison.OrdinalIgnoreCase))
            {
                page.Response.Redirect("~/Dashboard.aspx", true);
                return false;
            }

            page.Session["LoginRole"] = actualRole;
            return true;
        }

        /// <summary>
        /// Server-side multi-role guard for ASP.NET Web Forms pages.
        /// Re-verifies Role and IsActive against dbo.Users (requires UserAccount.GetById from Phase 1).
        /// </summary>
        public static bool RequireRoles(Page page, params string[] allowedRoles)
        {
            int userId = RequireLogin(page);
            if (userId == 0)
                return false;

            UserAccount user = new UserAccount();
            if (!user.GetById(userId) || !user.IsActive)
            {
                page.Session.Clear();
                page.Session.Abandon();
                JwtTokenService.ClearAuthCookie(page.Response);
                page.Response.Redirect("~/UserLogin.aspx?logout=1", false);
                HttpContext.Current?.ApplicationInstance?.CompleteRequest(); return false;
            }

            // Sync Session so Dashboard.Master reads the fresh role right after Page_Load completes
            page.Session["LoginRole"] = user.Role;

            if (allowedRoles == null || allowedRoles.Length == 0)
                return true;

            foreach (string allowed in allowedRoles)
            {
                if (string.Equals(user.Role, allowed, StringComparison.OrdinalIgnoreCase))
                    return true;
            }

            // Authenticated, but not permitted on this page -> send to their own portal
            page.Response.Redirect(RepUsers.GetDashboardUrlForRole(user.Role), false);
            HttpContext.Current?.ApplicationInstance?.CompleteRequest(); return false;
        }

        /// <summary>
        /// Server-side guard for [WebMethod(EnableSession = true)] endpoints.
        /// Throws HttpException (401/403) because Page_Load does NOT run on AJAX WebMethod calls.
        /// </summary>
        public static int RequireApiRoles(params string[] allowedRoles)
        {
            HttpContext ctx = HttpContext.Current;
            if (ctx == null || ctx.Session == null)
                throw new HttpException(403, "Session unavailable.");

            if (!(ctx.Session["IsAuthenticated"] is bool) || !(bool)ctx.Session["IsAuthenticated"])
                throw new HttpException(401, "Authentication required.");

            if (ctx.Session["LoginUserId"] == null)
                throw new HttpException(401, "User ID missing from session.");

            int userId = Convert.ToInt32(ctx.Session["LoginUserId"]);
            UserAccount user = new UserAccount();
            if (!user.GetById(userId) || !user.IsActive)
                throw new HttpException(403, "Account inactive or not found.");

            ctx.Session["LoginRole"] = user.Role;

            if (allowedRoles != null && allowedRoles.Length > 0)
            {
                bool matched = false;
                foreach (string allowed in allowedRoles)
                {
                    if (string.Equals(user.Role, allowed, StringComparison.OrdinalIgnoreCase))
                    {
                        matched = true;
                        break;
                    }
                }

                if (!matched)
                    throw new HttpException(403, "Access denied for your role.");
            }

            return userId;
        }
    }
}
