using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.SessionState;
using MyApplication01.Classes;

namespace MyApplication01.Handlers
{
    public class UploadImage : IHttpHandler, IRequiresSessionState
    {
        private const string Filename = "UploadImage.ashx.cs";
        private const int MaxFileSizeBytes = 5 * 1024 * 1024; // 5 MB

        private sealed class UploadPolicy
        {
            public string VirtualFolder { get; set; }
            public string[] AllowedRoles { get; set; }
            public string[] AllowedExtensions { get; set; }
        }

        private static readonly Dictionary<string, UploadPolicy> Policies =
            new Dictionary<string, UploadPolicy>(StringComparer.OrdinalIgnoreCase)
            {
                {
                    "contractors",
                    new UploadPolicy
                    {
                        VirtualFolder = "~/Uploads/Contractors/",
                        AllowedRoles = new[] { "Admin" },
                        AllowedExtensions = new[] { ".jpg", ".jpeg", ".png", ".webp", ".pdf" }
                    }
                },
                {
                    "projects",
                    new UploadPolicy
                    {
                        VirtualFolder = "~/Uploads/Projects/",
                        AllowedRoles = new[] { "Admin", "Employee" },
                        AllowedExtensions = new[] { ".jpg", ".jpeg", ".png", ".webp" }
                    }
                },
                {
                    "documents",
                    new UploadPolicy
                    {
                        VirtualFolder = "~/Uploads/Documents/",
                        AllowedRoles = new[] { "Admin", "Employee", "Agent", "Customer" },
                        AllowedExtensions = new[] { ".jpg", ".jpeg", ".png", ".webp", ".pdf" }
                    }
                }
            };

        public void ProcessRequest(HttpContext context)
        {
            context.Response.ContentType = "application/json";

            if (!string.Equals(context.Request.HttpMethod, "POST", StringComparison.OrdinalIgnoreCase))
            {
                WriteJson(context, 405, false, "Only POST uploads are allowed.");
                return;
            }

            string folderKey = (context.Request.Form["folder"] ?? context.Request.QueryString["folder"] ?? "documents").Trim();
            if (!Policies.TryGetValue(folderKey, out UploadPolicy policy))
            {
                WriteJson(context, 400, false, "Unsupported upload category.");
                return;
            }

            try
            {
                RoleSecurity.RequireApiRoles(policy.AllowedRoles);
            }
            catch (HttpException ex)
            {
                WriteJson(context, ex.GetHttpCode(), false, ex.Message);
                return;
            }

            if (context.Request.Files.Count == 0 || context.Request.Files[0] == null || context.Request.Files[0].ContentLength == 0)
            {
                WriteJson(context, 400, false, "Please choose a file to upload.");
                return;
            }

            HttpPostedFile file = context.Request.Files[0];
            if (file.ContentLength > MaxFileSizeBytes)
            {
                WriteJson(context, 413, false, "File exceeds the 5 MB limit.");
                return;
            }

            string ext = (Path.GetExtension(file.FileName) ?? string.Empty).ToLowerInvariant();
            if (!policy.AllowedExtensions.Contains(ext, StringComparer.OrdinalIgnoreCase))
            {
                WriteJson(context, 415, false, "File type not allowed. Permitted: " + string.Join(", ", policy.AllowedExtensions));
                return;
            }

            // Verify actual file header bytes (prevents renamed scripts masquerading as images/PDFs)
            if (!MatchesMagicBytes(file.InputStream, ext))
            {
                WriteJson(context, 415, false, "File content does not match the declared file type.");
                return;
            }

            try
            {
                string physicalDir = context.Server.MapPath(policy.VirtualFolder);
                if (!Directory.Exists(physicalDir))
                    Directory.CreateDirectory(physicalDir);

                string safeFileName = Guid.NewGuid().ToString("N") + ext;
                string fullPath = Path.Combine(physicalDir, safeFileName);
                file.SaveAs(fullPath);

                string virtualPath = policy.VirtualFolder + safeFileName;
                string resolvedUrl = VirtualPathUtility.ToAbsolute(virtualPath);

                WriteJson(context, 200, true, "File uploaded successfully.", new
                {
                    FileName = safeFileName,
                    OriginalName = Path.GetFileName(file.FileName),
                    FileUrl = resolvedUrl,
                    SizeBytes = file.ContentLength
                });
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "ProcessRequest", ex);
                WriteJson(context, 500, false, "Server error while saving file.");
            }
        }

        private static bool MatchesMagicBytes(Stream stream, string ext)
        {
            byte[] header = new byte[12];
            long originalPos = stream.Position;
            stream.Position = 0;
            int read = stream.Read(header, 0, header.Length);
            stream.Position = originalPos;

            if (read < 4) return false;

            if (ext == ".jpg" || ext == ".jpeg")
                return header[0] == 0xFF && header[1] == 0xD8 && header[2] == 0xFF;

            if (ext == ".png")
                return header[0] == 0x89 && header[1] == 0x50 && header[2] == 0x4E && header[3] == 0x47;

            if (ext == ".pdf")
                return header[0] == 0x25 && header[1] == 0x50 && header[2] == 0x44 && header[3] == 0x46; // %PDF

            if (ext == ".webp")
                return read >= 12
                    && header[0] == 0x52 && header[1] == 0x49 && header[2] == 0x46 && header[3] == 0x46 // RIFF
                    && header[8] == 0x57 && header[9] == 0x45 && header[10] == 0x42 && header[11] == 0x50; // WEBP

            return false;
        }

        private static void WriteJson(HttpContext context, int statusCode, bool success, string message, object extra = null)
        {
            context.Response.StatusCode = statusCode;
            context.Response.TrySkipIisCustomErrors = true;

            Dictionary<string, object> payload = new Dictionary<string, object>
            {
                { "Success", success },
                { "Message", message }
            };

            if (extra != null)
            {
                foreach (var prop in extra.GetType().GetProperties())
                    payload[prop.Name] = prop.GetValue(extra, null);
            }

            JavaScriptSerializer js = new JavaScriptSerializer();
            context.Response.Write(js.Serialize(payload));
        }

        public bool IsReusable => false;
    }
}