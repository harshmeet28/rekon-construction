using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;

namespace MyApplication01.Classes.Repository
{
    public class InquiryStatsDto
    {
        public int TotalInquiries { get; set; }
        public int NewInquiries { get; set; }
        public int TotalApplications { get; set; }
        public int NewApplications { get; set; }
    }

    public class InquiryRowDto
    {
        public int InquiryId { get; set; }
        public string ReferenceCode { get; set; }
        public string FullName { get; set; }
        public string Company { get; set; }
        public string Email { get; set; }
        public string Phone { get; set; }
        public string ProjectType { get; set; }
        public string ProjectLocation { get; set; }
        public string Message { get; set; }
        public string InquiryStatus { get; set; }
        public string AdminNotes { get; set; }
        public string CreatedAt { get; set; }
    }

    public class ApplicationRowDto
    {
        public int ApplicationId { get; set; }
        public string ReferenceCode { get; set; }
        public string FullName { get; set; }
        public string Email { get; set; }
        public string Phone { get; set; }
        public string Position { get; set; }
        public string Experience { get; set; }
        public string SummaryNote { get; set; }
        public string OriginalFileName { get; set; }
        public string ApplicationStatus { get; set; }
        public string AdminNotes { get; set; }
        public string CreatedAt { get; set; }
    }

    public class InquiryInboxResultDto
    {
        public bool Success { get; set; }
        public string Message { get; set; }
        public InquiryStatsDto Stats { get; set; } = new InquiryStatsDto();
        public List<InquiryRowDto> Inquiries { get; set; } = new List<InquiryRowDto>();
        public List<ApplicationRowDto> Applications { get; set; } = new List<ApplicationRowDto>();
    }

    public class InquiryActionResultDto
    {
        public bool Success { get; set; }
        public string Message { get; set; }
    }

    public class ResumeFileDto
    {
        public string ReferenceCode { get; set; }
        public string ResumeFileName { get; set; }
        public string OriginalFileName { get; set; }
    }

    public class RepInquiry
    {
        private const string Filename = "RepInquiry.cs";

        public static readonly string[] InquiryStatuses =
            { "New", "Contacted", "Quoted", "Closed" };

        public static readonly string[] ApplicationStatuses =
            { "New", "Reviewed", "Shortlisted", "Rejected", "Hired" };

        public static int SaveProjectInquiry(
            string referenceCode,
            string fullName,
            string company,
            string email,
            string phone,
            string projectType,
            string projectLocation,
            string message)
        {
            try
            {
                int newId = new InquiryData().InsertProjectInquiry(
                    Clip(referenceCode, 40),
                    Clip(fullName, 120),
                    Clip(company, 150),
                    Clip(email, 150),
                    Clip(phone, 20),
                    Clip(projectType, 100),
                    Clip(projectLocation, 120),
                    Clip(message, 2000));

                if (newId > 0)
                {
                    RepAudit.Log(
                        null,
                        "Public",
                        "INQUIRY_SUBMITTED",
                        "Inquiries",
                        newId.ToString(),
                        "New project inquiry " + referenceCode + " (" + projectType + ") from " + fullName + ".");
                }

                return newId;
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "SaveProjectInquiry", ex);
                return 0;
            }
        }

        public static int SaveCareerApplication(
            string referenceCode,
            string fullName,
            string email,
            string phone,
            string position,
            string experience,
            string summaryNote,
            string resumeFileName,
            string originalFileName)
        {
            try
            {
                int newId = new InquiryData().InsertCareerApplication(
                    Clip(referenceCode, 40),
                    Clip(fullName, 120),
                    Clip(email, 150),
                    Clip(phone, 20),
                    Clip(position, 120),
                    Clip(experience, 50),
                    Clip(summaryNote, 1000),
                    Clip(resumeFileName, 260),
                    Clip(originalFileName, 260));

                if (newId > 0)
                {
                    RepAudit.Log(
                        null,
                        "Public",
                        "APPLICATION_SUBMITTED",
                        "Careers",
                        newId.ToString(),
                        "New application " + referenceCode + " for " + position + " from " + fullName + ".");
                }

                return newId;
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "SaveCareerApplication", ex);
                return 0;
            }
        }

        public static InquiryInboxResultDto GetInboxData(string inquiryStatus, string applicationStatus, string search)
        {
            InquiryInboxResultDto result = new InquiryInboxResultDto { Success = true };

            try
            {
                InquiryData data = new InquiryData();

                DataTable dtStats = data.GetStats();
                if (dtStats != null && dtStats.Rows.Count > 0)
                {
                    DataRow s = dtStats.Rows[0];
                    result.Stats.TotalInquiries = ToInt(s["TotalInquiries"]);
                    result.Stats.NewInquiries = ToInt(s["NewInquiries"]);
                    result.Stats.TotalApplications = ToInt(s["TotalApplications"]);
                    result.Stats.NewApplications = ToInt(s["NewApplications"]);
                }

                DataTable dtInq = data.GetInquiries(inquiryStatus, search);
                if (dtInq != null)
                {
                    foreach (DataRow r in dtInq.Rows)
                    {
                        result.Inquiries.Add(new InquiryRowDto
                        {
                            InquiryId = ToInt(r["InquiryId"]),
                            ReferenceCode = ReadStr(r, "ReferenceCode"),
                            FullName = ReadStr(r, "FullName"),
                            Company = ReadStr(r, "Company"),
                            Email = ReadStr(r, "Email"),
                            Phone = ReadStr(r, "Phone"),
                            ProjectType = ReadStr(r, "ProjectType"),
                            ProjectLocation = ReadStr(r, "ProjectLocation"),
                            Message = ReadStr(r, "Message"),
                            InquiryStatus = ReadStr(r, "InquiryStatus", "New"),
                            AdminNotes = ReadStr(r, "AdminNotes"),
                            CreatedAt = FormatUtc(r["CreatedAt"])
                        });
                    }
                }

                DataTable dtApps = data.GetApplications(applicationStatus, search);
                if (dtApps != null)
                {
                    foreach (DataRow r in dtApps.Rows)
                    {
                        result.Applications.Add(new ApplicationRowDto
                        {
                            ApplicationId = ToInt(r["ApplicationId"]),
                            ReferenceCode = ReadStr(r, "ReferenceCode"),
                            FullName = ReadStr(r, "FullName"),
                            Email = ReadStr(r, "Email"),
                            Phone = ReadStr(r, "Phone"),
                            Position = ReadStr(r, "Position"),
                            Experience = ReadStr(r, "Experience"),
                            SummaryNote = ReadStr(r, "SummaryNote"),
                            OriginalFileName = ReadStr(r, "OriginalFileName"),
                            ApplicationStatus = ReadStr(r, "ApplicationStatus", "New"),
                            AdminNotes = ReadStr(r, "AdminNotes"),
                            CreatedAt = FormatUtc(r["CreatedAt"])
                        });
                    }
                }
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetInboxData", ex);
                result.Success = false;
                result.Message = "Unable to load inquiries & applications. Check dbo.Errors for details.";
            }

            return result;
        }

        public static InquiryActionResultDto UpdateInquiry(int actorUserId, string actorRole, int inquiryId, string status, string notes)
        {
            if (inquiryId <= 0)
                return new InquiryActionResultDto { Success = false, Message = "Invalid inquiry ID." };

            string matched = InquiryStatuses.FirstOrDefault(
                s => s.Equals((status ?? string.Empty).Trim(), StringComparison.OrdinalIgnoreCase));
            if (matched == null)
                return new InquiryActionResultDto { Success = false, Message = "Invalid inquiry status." };

            try
            {
                int affected = new InquiryData().UpdateInquiryStatus(inquiryId, matched, Clip(notes, 500));
                if (affected == 0)
                    return new InquiryActionResultDto { Success = false, Message = "Inquiry not found." };

                RepAudit.Log(actorUserId, actorRole, "INQUIRY_UPDATED", "Inquiries", inquiryId.ToString(),
                    "Updated project inquiry #" + inquiryId + " to " + matched + ".", null, matched);

                return new InquiryActionResultDto { Success = true, Message = "Inquiry #" + inquiryId + " updated to " + matched + "." };
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "UpdateInquiry", ex);
                return new InquiryActionResultDto { Success = false, Message = "Could not update inquiry." };
            }
        }

        public static InquiryActionResultDto UpdateApplication(int actorUserId, string actorRole, int applicationId, string status, string notes)
        {
            if (applicationId <= 0)
                return new InquiryActionResultDto { Success = false, Message = "Invalid application ID." };

            string matched = ApplicationStatuses.FirstOrDefault(
                s => s.Equals((status ?? string.Empty).Trim(), StringComparison.OrdinalIgnoreCase));
            if (matched == null)
                return new InquiryActionResultDto { Success = false, Message = "Invalid application status." };

            try
            {
                int affected = new InquiryData().UpdateApplicationStatus(applicationId, matched, Clip(notes, 500));
                if (affected == 0)
                    return new InquiryActionResultDto { Success = false, Message = "Application not found." };

                RepAudit.Log(actorUserId, actorRole, "APPLICATION_UPDATED", "Careers", applicationId.ToString(),
                    "Updated career application #" + applicationId + " to " + matched + ".", null, matched);

                return new InquiryActionResultDto { Success = true, Message = "Application #" + applicationId + " updated to " + matched + "." };
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "UpdateApplication", ex);
                return new InquiryActionResultDto { Success = false, Message = "Could not update application." };
            }
        }

        public static ResumeFileDto GetResumeFile(int applicationId)
        {
            if (applicationId <= 0) return null;

            try
            {
                DataTable dt = new InquiryData().GetResumeInfo(applicationId);
                if (dt == null || dt.Rows.Count == 0) return null;

                DataRow r = dt.Rows[0];
                return new ResumeFileDto
                {
                    ReferenceCode = ReadStr(r, "ReferenceCode"),
                    ResumeFileName = ReadStr(r, "ResumeFileName"),
                    OriginalFileName = ReadStr(r, "OriginalFileName")
                };
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetResumeFile", ex);
                return null;
            }
        }

        private static string FormatUtc(object val)
        {
            return val == null || val == DBNull.Value
                ? "-"
                : Convert.ToDateTime(val).ToString("dd MMM yyyy HH:mm");
        }

        private static int ToInt(object val)
        {
            return val == null || val == DBNull.Value ? 0 : Convert.ToInt32(val);
        }

        private static string ReadStr(DataRow r, string col, string fallback = "")
        {
            if (!r.Table.Columns.Contains(col) || r[col] == DBNull.Value) return fallback;
            string s = Convert.ToString(r[col]);
            return string.IsNullOrWhiteSpace(s) ? fallback : s.Trim();
        }

        private static string Clip(string val, int maxLen)
        {
            string s = (val ?? string.Empty).Trim();
            return s.Length > maxLen ? s.Substring(0, maxLen) : s;
        }
    }
}