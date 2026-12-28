using System;
using System.Web;
using System.Web.Script.Services;
using System.Web.Services;
using System.Web.UI;
using MyApplication01.Classes;
using MyApplication01.Classes.Repository;

namespace MyApplication01.Admin
{
    public partial class AddContractor : Page
    {
        protected int EditContractorId { get; private set; }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!RoleSecurity.RequireRoles(this, "Admin")) return;

            int id;
            if (int.TryParse(Request.QueryString["id"], out id) && id > 0)
            {
                EditContractorId = id;
                Page.Title = "Edit Contractor #" + id;
            }
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object GetContractorById(int contractorId)
        {
            try
            {
                RoleSecurity.RequireApiRoles("Admin");
            }
            catch (HttpException ex)
            {
                return new { Success = false, Message = ex.Message };
            }

            ContractorItemDto item = RepContractor.GetById(contractorId);
            if (item == null)
                return new { Success = false, Message = "Contractor not found." };

            return new { Success = true, Item = item };
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static ContractorActionResultDto SaveContractor(ContractorSaveRequest req)
        {
            int userId;
            try
            {
                userId = RoleSecurity.RequireApiRoles("Admin");
            }
            catch (HttpException ex)
            {
                return new ContractorActionResultDto { Success = false, Message = ex.Message };
            }

            return RepContractor.Save(req, userId);
        }
    }
}