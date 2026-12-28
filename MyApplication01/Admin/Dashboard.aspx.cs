using System;
using System.Web;
using System.Web.Script.Services;
using System.Web.Services;
using System.Web.UI;
using MyApplication01.Classes;
using MyApplication01.Classes.Repository;

namespace MyApplication01
{
    public partial class AdminDashboard : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            RoleSecurity.RequireRole(this, "Admin");
        }

        private static int RequireAdminSession()
        {
            HttpContext ctx = HttpContext.Current;
            if (ctx == null || ctx.Session == null)
                throw new HttpException(403, "Session unavailable.");

            if (!(ctx.Session["IsAuthenticated"] is bool) || !(bool)ctx.Session["IsAuthenticated"])
                throw new HttpException(403, "Authentication required.");

            if (ctx.Session["LoginUserId"] == null)
                throw new HttpException(403, "User ID missing from session.");

            if (!string.Equals(Convert.ToString(ctx.Session["LoginRole"]), "Admin", StringComparison.OrdinalIgnoreCase))
                throw new HttpException(403, "Admin role required.");

            return Convert.ToInt32(ctx.Session["LoginUserId"]);
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static DashboardViewDto GetDashboardData(string search, string role, int status, int page)
        {
            int currentUserId = RequireAdminSession();
            return RepDashboard.GetAdminDashboard(currentUserId, search, role, status, page, 10);
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static AuthResult UpdateUserRole(int userId, string newRole)
        {
            int currentUserId = RequireAdminSession();
            return RepUsers.UpdateUserRole(userId, newRole, currentUserId);
        }
    }
}