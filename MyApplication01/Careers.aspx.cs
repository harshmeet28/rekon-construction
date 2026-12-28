using System;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using System.Web.UI;
using MyApplication01.Classes;
using MyApplication01.Classes.Repository;

namespace MyApplication01
{
    public partial class Careers : Page
    {
        private static readonly string[] AllowedExtensions = { ".pdf", ".doc", ".docx" };
        private const int MaxResumeBytes = 5 * 1024 * 1024;

        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected void btnSubmitApplication_Click(object sender, EventArgs e)
        {
            string fullName = txtFullName.Text.Trim();
            string email = txtEmail.Text.Trim();
            string phone = txtPhone.Text.Trim();
            string position = ddlPosition.SelectedValue;
            string experience = ddlExperience.SelectedValue;
            string note = txtNote.Text.Trim();

            if (string.IsNullOrWhiteSpace(fullName) ||
                string.IsNullOrWhiteSpace(email) ||
                string.IsNullOrWhiteSpace(phone) ||
                string.IsNullOrWhiteSpace(position) ||
                string.IsNullOrWhiteSpace(experience))
            {
                ShowAlert("Please complete all required fields marked with *.", false);
                return;
            }

            if (fullName.Length > 120 || email.Length > 150 || note.Length > 1000)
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
                ShowAlert("Please enter a valid 10-digit Indian mobile number.", false);
                return;
            }

            if (!fuResume.HasFile)
            {
                ShowAlert("Please attach your resume in PDF, DOC, or DOCX format.", false);
                return;
            }

            string ext = Path.GetExtension(fuResume.FileName).ToLowerInvariant();
            if (!AllowedExtensions.Contains(ext))
            {
                ShowAlert("Unsupported file type. Upload a PDF, DOC, or DOCX resume.", false);
                return;
            }

            if (fuResume.PostedFile.ContentLength <= 0 || fuResume.PostedFile.ContentLength > MaxResumeBytes)
            {
                ShowAlert("Resume file must be non-empty and under 5 MB.", false);
                return;
            }

            if (!HasValidFileSignature(fuResume.PostedFile.InputStream, ext))
            {
                ShowAlert("The uploaded file contents do not match the selected PDF/DOC/DOCX format.", false);
                return;
            }

            string suffix = Guid.NewGuid().ToString("N").Substring(0, 4).ToUpperInvariant();
            string referenceId = "RK-HR-" + DateTime.UtcNow.ToString("yyMMddHHmmss") + "-" + suffix;

            try
            {
                // Saved inside App_Data so IIS does not expose applicant resumes over direct URLs
                string resumeDir = Server.MapPath("~/App_Data/Resumes");
                if (!Directory.Exists(resumeDir))
                    Directory.CreateDirectory(resumeDir);

                string savedName = referenceId + "_" + Guid.NewGuid().ToString("N") + ext;
                fuResume.SaveAs(Path.Combine(resumeDir, savedName));
                string originalFileName = Path.GetFileName(fuResume.FileName);
                int savedAppId = RepInquiry.SaveCareerApplication(
                    referenceId, fullName, email, phone, position, experience, note, savedName, originalFileName);

                if (savedAppId <= 0)
                {
                    try { File.Delete(Path.Combine(resumeDir, savedName)); } catch { }
                    ShowAlert("We could not save your application right now. Please try again shortly.", false);
                    return;
                }
            }
            catch (Exception ex)
            {
                new ClsException("Careers.aspx.cs", "btnSubmitApplication_Click", ex);
                ShowAlert("Unable to save your resume right now. Please try again shortly.", false);
                return;
            }

            txtFullName.Text = string.Empty;
            txtEmail.Text = string.Empty;
            txtPhone.Text = string.Empty;
            ddlPosition.SelectedIndex = 0;
            ddlExperience.SelectedIndex = 0;
            txtNote.Text = string.Empty;

            ShowAlert(
                "Thank you, " + Server.HtmlEncode(fullName) +
                ". Your application for " + Server.HtmlEncode(position) +
                " has been received (Ref: " + referenceId + "). Our HR team will respond within 3 business days.",
                true);
        }

        private static bool HasValidFileSignature(Stream stream, string ext)
        {
            if (stream == null || stream.Length < 8)
                return false;

            long originalPos = stream.CanSeek ? stream.Position : 0;
            byte[] header = new byte[8];
            int read = stream.Read(header, 0, header.Length);

            if (stream.CanSeek)
                stream.Position = originalPos;

            if (read < 5)
                return false;

            if (ext == ".pdf")
            {
                // %PDF-
                return header[0] == 0x25 && header[1] == 0x50 && header[2] == 0x44
                    && header[3] == 0x46 && header[4] == 0x2D;
            }

            if (ext == ".doc")
            {
                // OLE Compound File header
                return read == 8
                    && header[0] == 0xD0 && header[1] == 0xCF && header[2] == 0x11 && header[3] == 0xE0
                    && header[4] == 0xA1 && header[5] == 0xB1 && header[6] == 0x1A && header[7] == 0xE1;
            }

            if (ext == ".docx")
            {
                // ZIP/OOXML header (PK\x03\x04)
                return header[0] == 0x50 && header[1] == 0x4B
                    && header[2] == 0x03 && header[3] == 0x04;
            }

            return false;
        }

        private void ShowAlert(string message, bool isSuccess)
        {
            pnlCareerAlert.Visible = true;
            pnlCareerAlert.CssClass = isSuccess ? "cr-alert cr-alert-success" : "cr-alert cr-alert-error";
            lblCareerAlert.Text = message;
        }
    }
}