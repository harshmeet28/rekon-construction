using System;
using System.Web;
using System.Web.Script.Services;
using System.Web.Services;
using System.Web.UI;
using MyApplication01.Classes;
using MyApplication01.Classes.Repository;

namespace MyApplication01
{
    public partial class CustomerDashboard : Page
    {
        protected string CustomerDisplayName { get; private set; } = "Customer";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!RoleSecurity.RequireRoles(this, "Customer", "Admin")) return;

            string customerName = Convert.ToString(Session["LoginName"]);
            CustomerDisplayName = string.IsNullOrWhiteSpace(customerName)
                ? "Customer"
                : customerName.Trim();
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object GetPortalData()
        {
            int userId;
            try
            {
                userId = RoleSecurity.RequireApiRoles("Customer", "Admin");
            }
            catch (HttpException ex)
            {
                return new { Success = false, Message = ex.Message };
            }

            HttpContext ctx = HttpContext.Current;
            string name = Convert.ToString(ctx.Session["LoginName"]);
            string role = Convert.ToString(ctx.Session["LoginRole"]);

            PortalDashboardDto dto = RepPortal.GetPortalDashboard(userId, name, role, includeFeaturedProjects: true);
            return new { Success = true, Data = dto };
        }
    }
}