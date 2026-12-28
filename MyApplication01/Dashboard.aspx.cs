using MyApplication01.Classes;
using MyApplication01.Classes.Repository;
using System;
using System.Web.UI;

namespace MyApplication01
{
    public partial class Dashboard : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
  
            if (!RoleSecurity.RequireRoles(this)) return;

            string role = Convert.ToString(Session["LoginRole"]);
            Response.Redirect(RepUsers.GetDashboardUrlForRole(role), false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
