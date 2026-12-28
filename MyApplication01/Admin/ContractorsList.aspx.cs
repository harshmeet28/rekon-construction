using System;
using System.Web;
using System.Web.Script.Services;
using System.Web.Services;
using System.Web.UI;
using MyApplication01.Classes;
using MyApplication01.Classes.Repository;

namespace MyApplication01.Admin
{
    public partial class ContractorsList : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!RoleSecurity.RequireRoles(this, "Admin")) return;
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static ContractorListResultDto GetContractors(string search, string category, int status, int page)
        {
            try
            {
                RoleSecurity.RequireApiRoles("Admin");
            }
            catch (HttpException ex)
            {
                return new ContractorListResultDto { Success = false, Message = ex.Message };
            }

            return RepContractor.GetPagedList(search, category, status, page, 10);
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static ContractorActionResultDto ToggleContractorStatus(int contractorId)
        {
            try
            {
                RoleSecurity.RequireApiRoles("Admin");
            }
            catch (HttpException ex)
            {
                return new ContractorActionResultDto { Success = false, Message = ex.Message };
            }

            return RepContractor.ToggleActive(contractorId);
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static ContractorActionResultDto DeleteContractor(int contractorId)
        {
            try
            {
                RoleSecurity.RequireApiRoles("Admin");
            }
            catch (HttpException ex)
            {
                return new ContractorActionResultDto { Success = false, Message = ex.Message };
            }

            return RepContractor.Delete(contractorId);
        }
    }
}