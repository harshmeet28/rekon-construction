using System;
using System.Web;
using System.Web.Script.Services;
using System.Web.Services;
using System.Web.UI;
using MyApplication01.Classes;
using MyApplication01.Classes.Repository;

namespace MyApplication01.Admin
{
    public partial class AuditLogs : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!RoleSecurity.RequireRoles(this, "Admin")) return;
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static AuditDashboardResultDto GetAuditLogs(string module, string search, int page)
        {
            try
            {
                RoleSecurity.RequireApiRoles("Admin");
            }
            catch (HttpException ex)
            {
                return new AuditDashboardResultDto { Success = false, Message = ex.Message };
            }

            return RepAudit.GetAuditData(module, search, page, 15);
        }
    }
}