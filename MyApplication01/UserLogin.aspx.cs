using System;
using System.Web.Services;
using System.Web.UI;
using MyApplication01.Classes.Repository;

namespace MyApplication01
{
    public partial class UserLogin : Page
    {
        public string InitialMessage = "";

        protected void Page_Init(object sender, EventArgs e)
        {
            if (Session["UserUniqueID"] == null)
                Session["UserUniqueID"] = Guid.NewGuid().ToString("N");

            Page.ViewStateUserKey = Session["UserUniqueID"].ToString();
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && Request.QueryString["logout"] == "1")
            {
                RepUsers.Logout();
                InitialMessage = "You have been logged out safely.";
            }
        }

        [WebMethod(EnableSession = true)]
        public static AuthResult LoginUser(string identifier, string password, string role)
        {
            return RepUsers.LoginUser(identifier, password, role);
        }

        [WebMethod(EnableSession = true)]
        public static AuthResult ResendLoginOtp()
        {
            return RepUsers.ResendLoginOtp();
        }

        [WebMethod(EnableSession = true)]
        public static AuthResult VerifyLoginOtp(string otp)
        {
            return RepUsers.VerifyLoginOtp(otp);
        }

        [WebMethod(EnableSession = true)]
        public static AuthResult SendResetOtp(string identifier)
        {
            return RepUsers.SendResetOtp(identifier);
        }

        [WebMethod(EnableSession = true)]
        public static AuthResult ResendResetOtp()
        {
            return RepUsers.ResendResetOtp();
        }

        [WebMethod(EnableSession = true)]
        public static AuthResult VerifyResetOtp(string otp)
        {
            return RepUsers.VerifyResetOtp(otp);
        }

        [WebMethod(EnableSession = true)]
        public static AuthResult ResetPassword(string newPassword, string confirmPassword)
        {
            return RepUsers.ResetPassword(newPassword, confirmPassword);
        }

        [WebMethod(EnableSession = true)]
        public static AuthResult ClearResetFlow()
        {
            return RepUsers.ClearResetFlow();
        }

        [WebMethod(EnableSession = true)]
        public static AuthResult Logout()
        {
            return RepUsers.Logout();
        }
    }
}