using System;
using System.Web;
using System.Web.Script.Services;
using System.Web.Services;
using System.Web.UI;
using MyApplication01.Classes;
using MyApplication01.Classes.Repository;

namespace MyApplication01.Agent
{
    public partial class Dashboard : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!RoleSecurity.RequireRoles(this, "Agent", "Admin")) return;

            if (!IsPostBack)
            {
                string agentName = Convert.ToString(Session["LoginName"]);
                lblAgentName.Text = Server.HtmlEncode(
                    string.IsNullOrWhiteSpace(agentName) ? "Partner" : agentName.Trim());
            }
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object GetAgentPortalData()
        {
            int userId;
            try
            {
                userId = RoleSecurity.RequireApiRoles("Agent", "Admin");
            }
            catch (HttpException ex)
            {
                return new { Success = false, Message = ex.Message };
            }

            HttpContext ctx = HttpContext.Current;
            string name = Convert.ToString(ctx.Session["LoginName"]);
            string role = Convert.ToString(ctx.Session["LoginRole"]);

            AgentDashboardViewDto dto = RepAgentDashboard.GetAgentDashboard(userId, name, role);
            return new { Success = true, Data = dto };
        }
    }
}