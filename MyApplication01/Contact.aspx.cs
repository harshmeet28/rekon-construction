using System;
using System.Text.RegularExpressions;
using System.Web.UI;
using MyApplication01.Classes.Repository;

namespace MyApplication01
{
    public partial class Contact : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected void btnSendInquiry_Click(object sender, EventArgs e)
        {
            string name = txtName.Text.Trim();
            string company = txtCompany.Text.Trim();
            string email = txtEmail.Text.Trim();
            string phone = txtPhone.Text.Trim();
            string projectType = ddlProjectType.SelectedValue;
            string location = txtLocation.Text.Trim();
            string message = txtMessage.Text.Trim();

            if (string.IsNullOrWhiteSpace(name) ||
                string.IsNullOrWhiteSpace(email) ||
                string.IsNullOrWhiteSpace(phone) ||
                string.IsNullOrWhiteSpace(projectType) ||
                string.IsNullOrWhiteSpace(location) ||
                string.IsNullOrWhiteSpace(message))
            {
                ShowAlert("Please fill in all required fields marked with *.", false);
                return;
            }

            if (name.Length > 120 || company.Length > 150 || email.Length > 150 ||
                location.Length > 120 || message.Length > 2000)
            {
                ShowAlert("One or more fields exceed the allowed character limit.", false);
                return;
            }

            if (!Regex.IsMatch(email, @"^[^@\s]+@[^@\s]+\.[^@\s]+$"))
            {
                ShowAlert("Please enter a valid email address.", false);
                return;
            }

            if (!Regex.IsMatch(phone, @"^[6-9]\d{9}$"))
            {
                ShowAlert("Please enter a valid 10-digit Indian phone number.", false);
                return;
            }



            // Optional: Persist inquiry into SQL Server via a stored procedure (e.g., sp_InsertProjectInquiry).

            string suffix = Guid.NewGuid().ToString("N").Substring(0, 4).ToUpperInvariant();
            string inquiryRef = "RK-INQ-" + DateTime.UtcNow.ToString("yyMMddHHmmss") + "-" + suffix;

            int savedId = RepInquiry.SaveProjectInquiry(
                inquiryRef, name, company, email, phone, projectType, location, message);

            if (savedId <= 0)
            {
                ShowAlert("We could not save your inquiry right now. Please try again shortly.", false);
                return;
            }

            txtName.Text = string.Empty;
            txtCompany.Text = string.Empty;
            txtEmail.Text = string.Empty;
            txtPhone.Text = string.Empty;
            ddlProjectType.SelectedIndex = 0;
            txtLocation.Text = string.Empty;
            txtMessage.Text = string.Empty;

            ShowAlert(
                "Thank you, " + Server.HtmlEncode(name) +
                ". Your " + Server.HtmlEncode(projectType) +
                " inquiry has been logged (Ref: " + inquiryRef +
                "). An estimation engineer will contact you within 1 business day.",
                true);
        }

        private void ShowAlert(string message, bool isSuccess)
        {
            pnlContactAlert.Visible = true;
            pnlContactAlert.CssClass = isSuccess ? "ct-alert ct-alert-success" : "ct-alert ct-alert-error";
            lblContactAlert.Text = message;
        }
    }
}