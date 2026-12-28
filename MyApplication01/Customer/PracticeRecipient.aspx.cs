using System;
using System.Web;
using System.Web.Script.Services;
using System.Web.Services;
using System.Web.UI;
using MyApplication01.Classes;
using MyApplication01.Classes.Repository;

namespace MyApplication01.Customer
{
    public partial class PracticeRecipient : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!RoleSecurity.RequireRoles(this, "Customer", "Admin")) return;
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static PracticeRecipientSaveResultDto SaveRecipient(PracticeRecipientRequest data)
        {
            int userId;
            try
            {
                userId = RoleSecurity.RequireApiRoles("Customer", "Admin");
            }
            catch (HttpException ex)
            {
                return new PracticeRecipientSaveResultDto { Success = false, Message = ex.Message };
            }

            string role = Convert.ToString(HttpContext.Current.Session["LoginRole"]);
            return RepPracticeRecipient.Save(data, userId, role);
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static PracticeRecipientListResultDto GetRecipients()
        {
            int userId;
            try
            {
                userId = RoleSecurity.RequireApiRoles("Customer", "Admin");
            }
            catch (HttpException ex)
            {
                return new PracticeRecipientListResultDto { Success = false, Message = ex.Message };
            }

            return RepPracticeRecipient.GetByUser(userId);
        }
    }
}