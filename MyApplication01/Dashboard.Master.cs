using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;
using MyApplication01.Classes;
using MyApplication01.Classes.Repository;

namespace MyApplication01
{
    public partial class DashboardMaster : MasterPage
    {
        protected void Page_Init(object sender, EventArgs e)
        {
            // Binds ViewState to this user's session GUID (blocks ViewState CSRF reuse)
            if (Session["UserUniqueID"] == null)
                Session["UserUniqueID"] = Guid.NewGuid().ToString("N");

            Page.ViewStateUserKey = Session["UserUniqueID"].ToString();

            // Centralized login gate for every page using Dashboard.Master
            if (RoleSecurity.RequireLogin(this.Page) == 0)
                return;
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Response.IsRequestBeingRedirected || Session["LoginRole"] == null)
                return;

            string userName = Convert.ToString(Session["LoginName"]);
            if (string.IsNullOrWhiteSpace(userName))
                userName = "REKON User";

            string role = Convert.ToString(Session["LoginRole"]) ?? "User";

            lblSideName.Text = userName;
            lblSideRole.Text = role;
            lblTopRole.Text = role + " • Live";
            lblUserInitials.Text = GetInitials(userName);
            lblBreadcrumbPage.Text = string.IsNullOrWhiteSpace(Page.Title) ? "Dashboard" : Page.Title;

            lnkQuickAddProject.Visible = string.Equals(role, "Admin", StringComparison.OrdinalIgnoreCase);

            if (!IsPostBack)
            {
                BindMenus(role);
            }
        }

        private void BindMenus(string role)
        {
            List<MenuSectionDto> sections = RepMenu.GetGroupedMenus(role);
            rptSections.DataSource = sections;
            rptSections.DataBind();
        }

        protected void rptSections_ItemDataBound(object sender, RepeaterItemEventArgs e)
        {
            if (e.Item.ItemType != ListItemType.Item && e.Item.ItemType != ListItemType.AlternatingItem)
                return;

            MenuSectionDto section = e.Item.DataItem as MenuSectionDto;
            Repeater rptItems = e.Item.FindControl("rptSectionItems") as Repeater;

            if (section != null && rptItems != null)
            {
                rptItems.DataSource = section.Items;
                rptItems.DataBind();
            }
        }

        protected string SafeUrl(object urlObj)
        {
            string url = Convert.ToString(urlObj);
            if (string.IsNullOrWhiteSpace(url) || url.Trim() == "#")
                return "#";

            return ResolveUrl(url.Trim());
        }

        protected string GetNavCssClass(object urlObj, object matchUrlsObj)
        {
            string currentPath = Request.AppRelativeCurrentExecutionFilePath;
            bool isActive = RepMenu.IsUrlActive(
                currentPath,
                Convert.ToString(urlObj),
                Convert.ToString(matchUrlsObj));

            return isActive ? "rk-nav-link active" : "rk-nav-link";
        }

        protected string GetIconSvg(object iconKeyObj)
        {
            string key = (Convert.ToString(iconKeyObj) ?? "grid").Trim().ToLowerInvariant();
            switch (key)
            {
                case "dashboard":
                    return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='3' y='3' width='7' height='7' rx='1'/><rect x='14' y='3' width='7' height='7' rx='1'/><rect x='14' y='14' width='7' height='7' rx='1'/><rect x='3' y='14' width='7' height='7' rx='1'/></svg>";
                case "users":
                    return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2'/><circle cx='9' cy='7' r='4'/><path d='M23 21v-2a4 4 0 0 0-3-3.87'/><path d='M16 3.13a4 4 0 0 1 0 7.75'/></svg>";
                case "building":
                    return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='4' y='2' width='16' height='20' rx='2'/><path d='M9 22v-4h6v4'/><line x1='8' y1='6' x2='8' y2='6.01'/><line x1='16' y1='6' x2='16' y2='6.01'/><line x1='12' y1='6' x2='12' y2='6.01'/><line x1='8' y1='10' x2='8' y2='10.01'/><line x1='16' y1='10' x2='16' y2='10.01'/><line x1='12' y1='10' x2='12' y2='10.01'/></svg>";
                case "cart":
                    return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><circle cx='9' cy='21' r='1'/><circle cx='20' cy='21' r='1'/><path d='M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6'/></svg>";
                case "store":
                    return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z'/><polyline points='9 22 9 12 15 12 15 22'/></svg>";
                case "receipt":
                    return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z'/><polyline points='14 2 14 8 20 8'/><line x1='16' y1='13' x2='8' y2='13'/><line x1='16' y1='17' x2='8' y2='17'/></svg>";
                case "target":
                    return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><circle cx='12' cy='12' r='10'/><circle cx='12' cy='12' r='6'/><circle cx='12' cy='12' r='2'/></svg>";
                case "briefcase":
                    return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='2' y='7' width='20' height='14' rx='2'/><path d='M16 21V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16'/></svg>";
                case "award":
                    return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><circle cx='12' cy='8' r='6'/><path d='M15.477 12.89L17 22l-5-3-5 3 1.523-9.11'/></svg>";
                case "layers":
                    return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><polygon points='12 2 2 7 12 12 22 7 12 2'/><polyline points='2 17 12 22 22 17'/><polyline points='2 12 12 17 22 12'/></svg>";
                case "user":
                    return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2'/><circle cx='12' cy='7' r='4'/></svg>";
                case "code":
                    return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><polyline points='16 18 22 12 16 6'/><polyline points='8 6 2 12 8 18'/></svg>";
                case "map":
                    return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><polygon points='1 6 1 22 8 18 16 22 23 18 23 2 16 6 8 2 1 6'/><line x1='8' y1='2' x2='8' y2='18'/><line x1='16' y1='6' x2='16' y2='22'/></svg>";
                default:
                    return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><circle cx='12' cy='12' r='4'/></svg>";
            }
        }

        private static string GetInitials(string name)
        {
            string[] parts = (name ?? string.Empty)
                .Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries)
                .Take(2)
                .ToArray();

            if (parts.Length == 0) return "RK";
            if (parts.Length == 1) return parts[0].Substring(0, Math.Min(2, parts[0].Length)).ToUpperInvariant();
            return (parts[0][0].ToString() + parts[1][0].ToString()).ToUpperInvariant();
        }
    }
}