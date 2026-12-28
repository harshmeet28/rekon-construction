using System;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using MyApplication01.Classes;
using MyApplication01.Classes.Repository;

namespace MyApplication01
{
    public partial class EmployeeDashboard : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!RoleSecurity.RequireRoles(this, "Employee", "Admin")) return;
        }

        [WebMethod(EnableSession = true)]
        public static RecipientSaveResultDto SaveRecipient(RecipientRequest data)
        {
            int userId;
            try
            {
                userId = RoleSecurity.RequireApiRoles("Employee", "Admin");
            }
            catch (HttpException ex)
            {
                return new RecipientSaveResultDto { Success = false, Message = ex.Message };
            }

            string role = Convert.ToString(HttpContext.Current.Session["LoginRole"]);
            return RepRecipient.Save(data, userId, role);
        }

        [WebMethod(EnableSession = true)]
        public static RecipientListResultDto GetRecipients()
        {
            int userId;
            try
            {
                userId = RoleSecurity.RequireApiRoles("Employee", "Admin");
            }
            catch (HttpException ex)
            {
                return new RecipientListResultDto { Success = false, Message = ex.Message };
            }

            return RepRecipient.GetByUser(userId);
        }
    }
}