using System;
using System.IO;
using System.Text.RegularExpressions;
using System.Web;
using System.Web.Script.Services;
using System.Web.Services;
using System.Web.UI;
using MyApplication01.Classes;
using MyApplication01.Classes.Repository;

namespace MyApplication01.Admin
{
    public partial class Inquiries : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!RoleSecurity.RequireRoles(this, "Admin")) return;

            int downloadAppId;
            if (int.TryParse(Request.QueryString["downloadAppId"], out downloadAppId) && downloadAppId > 0)
            {
                StreamResume(downloadAppId);
            }
        }

        private void StreamResume(int applicationId)
        {
            ResumeFileDto info = RepInquiry.GetResumeFile(applicationId);
            if (info == null || string.IsNullOrWhiteSpace(info.ResumeFileName))
            {
                WriteNotFound("Resume record not found.");
                return;
            }

            string safeStoredName = Path.GetFileName(info.ResumeFileName);
            string ext = Path.GetExtension(safeStoredName).ToLowerInvariant();
            if (ext != ".pdf" && ext != ".doc" && ext != ".docx")
            {
                WriteNotFound("Unsupported resume file type.");
                return;
            }

            string resumeDir = Server.MapPath("~/App_Data/Resumes");
            string baseDir = Path.GetFullPath(resumeDir).TrimEnd(Path.DirectorySeparatorChar) + Path.DirectorySeparatorChar;
            string fullPath = Path.GetFullPath(Path.Combine(resumeDir, safeStoredName));

            if (!fullPath.StartsWith(baseDir, StringComparison.OrdinalIgnoreCase) || !File.Exists(fullPath))
            {
                WriteNotFound("Resume file is missing from server storage.");
                return;
            }

            string contentType = ext == ".pdf"
                ? "application/pdf"
                : (ext == ".doc"
                    ? "application/msword"
                    : "application/vnd.openxmlformats-officedocument.wordprocessingml.document");

            string safeRef = Regex.Replace(info.ReferenceCode ?? ("app_" + applicationId), @"[^A-Za-z0-9_-]", "_");
            string downloadName = "REKON-Resume-" + safeRef + ext;

            Response.Clear();
            Response.ContentType = contentType;
            Response.AddHeader("X-Content-Type-Options", "nosniff");
            Response.AddHeader("Content-Disposition", "attachment; filename=\"" + downloadName + "\"");
            Response.TransmitFile(fullPath);
            Context.ApplicationInstance.CompleteRequest();
        }

        private void WriteNotFound(string message)
        {
            Response.Clear();
            Response.StatusCode = 404;
            Response.ContentType = "text/plain; charset=utf-8";
            Response.Write(message);
            Context.ApplicationInstance.CompleteRequest();
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static InquiryInboxResultDto GetInboxData(string inquiryStatus, string applicationStatus, string search)
        {
            try
            {
                RoleSecurity.RequireApiRoles("Admin");
            }
            catch (HttpException ex)
            {
                return new InquiryInboxResultDto { Success = false, Message = ex.Message };
            }

            return RepInquiry.GetInboxData(inquiryStatus, applicationStatus, search);
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static InquiryActionResultDto UpdateInquiry(int inquiryId, string status, string notes)
        {
            int userId;
            try
            {
                userId = RoleSecurity.RequireApiRoles("Admin");
            }
            catch (HttpException ex)
            {
                return new InquiryActionResultDto { Success = false, Message = ex.Message };
            }

            string role = Convert.ToString(HttpContext.Current.Session["LoginRole"]);
            return RepInquiry.UpdateInquiry(userId, role, inquiryId, status, notes);
        }

        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static InquiryActionResultDto UpdateApplication(int applicationId, string status, string notes)
        {
            int userId;
            try
            {
                userId = RoleSecurity.RequireApiRoles("Admin");
            }
            catch (HttpException ex)
            {
                return new InquiryActionResultDto { Success = false, Message = ex.Message };
            }

            string role = Convert.ToString(HttpContext.Current.Session["LoginRole"]);
            return RepInquiry.UpdateApplication(userId, role, applicationId, status, notes);
        }
    }
}