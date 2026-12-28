using System;
using System.Web.Services;
using System.Web.UI;
using MyApplication01.Classes.Repository;

namespace MyApplication01
{
    public partial class Register : Page
    {
        protected void Page_Init(object sender, EventArgs e)
        {
            if (Session["UserUniqueID"] == null)
                Session["UserUniqueID"] = Guid.NewGuid().ToString("N");

            Page.ViewStateUserKey = Session["UserUniqueID"].ToString();
        }

        protected void Page_Load(object sender, EventArgs e)
        {
        }

        [WebMethod(EnableSession = true)]
        public static AuthResult SendRegistrationOtp(string phone)
        {
            return RepUsers.SendRegistrationOtp(phone);
        }

        [WebMethod(EnableSession = true)]
        public static AuthResult ResendRegistrationOtp()
        {
            return RepUsers.ResendRegistrationOtp();
        }

        [WebMethod(EnableSession = true)]
        public static AuthResult VerifyRegistrationOtp(string otp)
        {
            return RepUsers.VerifyRegistrationOtp(otp);
        }

        [WebMethod(EnableSession = true)]
        public static AuthResult ResetRegistration()
        {
            return RepUsers.ResetRegistration();
        }

        [WebMethod(EnableSession = true)]
        public static AuthResult RegisterUser(
            string firstName,
            string middleName,
            string lastName,
            string email,
            string confirmEmail,
            string password,
            string confirmPassword,
            string dob,
            string gender,
            bool offersAccepted,
            bool termsAccepted)
        {
            return RepUsers.RegisterUser(
                firstName,
                middleName,
                lastName,
                email,
                confirmEmail,
                password,
                confirmPassword,
                dob,
                gender,
                offersAccepted,
                termsAccepted);
        }
    }
}