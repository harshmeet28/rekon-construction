using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text.RegularExpressions;

namespace MyApplication01.Classes.Repository
{
    public class ContractorSaveRequest
    {
        public int ContractorId { get; set; }
        public string CompanyName { get; set; }
        public string ContactPerson { get; set; }
        public string Category { get; set; }
        public string Phone { get; set; }
        public string Email { get; set; }
        public string GSTIN { get; set; }
        public string PANNumber { get; set; }
        public string City { get; set; }
        public string State { get; set; }
        public string Address { get; set; }
        public decimal Rating { get; set; }
        public string LogoPath { get; set; }
        public string LicenseDocPath { get; set; }
        public string Notes { get; set; }
        public bool IsActive { get; set; }
    }

    public class ContractorItemDto
    {
        public int ContractorId { get; set; }
        public string CompanyName { get; set; }
        public string Initials { get; set; }
        public string ContactPerson { get; set; }
        public string Category { get; set; }
        public string Phone { get; set; }
        public string Email { get; set; }
        public string GSTIN { get; set; }
        public string PANNumber { get; set; }
        public string City { get; set; }
        public string State { get; set; }
        public string Address { get; set; }
        public decimal Rating { get; set; }
        public string LogoPath { get; set; }
        public string LicenseDocPath { get; set; }
        public string Notes { get; set; }
        public bool IsActive { get; set; }
        public string CreatedAt { get; set; }
    }

    public class ContractorStatsDto
    {
        public int TotalContractors { get; set; }
        public int ActiveContractors { get; set; }
        public int GstVerifiedCount { get; set; }
        public int UniqueCategories { get; set; }
        public decimal AvgRating { get; set; }
    }

    public class ContractorListResultDto
    {
        public bool Success { get; set; }
        public string Message { get; set; }
        public ContractorStatsDto Stats { get; set; } = new ContractorStatsDto();
        public int TotalRecords { get; set; }
        public int CurrentPage { get; set; }
        public int TotalPages { get; set; }
        public List<ContractorItemDto> Items { get; set; } = new List<ContractorItemDto>();
    }

    public class ContractorActionResultDto
    {
        public bool Success { get; set; }
        public int ContractorId { get; set; }
        public string Message { get; set; }
        public Dictionary<string, string> FieldErrors { get; set; } = new Dictionary<string, string>();
    }

    public class RepContractor
    {
        private const string Filename = "RepContractor.cs";

        public static readonly string[] AllowedCategories =
        {
            "Civil Construction",
            "Electrical",
            "Plumbing & Sanitary",
            "Interior & Finishing",
            "Structural Engineering",
            "HVAC",
            "Architecture",
            "Material Supplier",
            "Other"
        };

        private static readonly Regex RxEmail = new Regex(@"^[^@\s]+@[^@\s]+\.[^@\s]+$", RegexOptions.Compiled);
        private static readonly Regex RxPhone = new Regex(@"^\+?[0-9]{10,15}$", RegexOptions.Compiled);
        private static readonly Regex RxGstin = new Regex(@"^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$", RegexOptions.Compiled);
        private static readonly Regex RxPan = new Regex(@"^[A-Z]{5}[0-9]{4}[A-Z]{1}$", RegexOptions.Compiled);
        private static readonly Regex RxPlace = new Regex(@"^[A-Za-z][A-Za-z\s.&'-]{1,79}$", RegexOptions.Compiled);

        public static ContractorListResultDto GetPagedList(
            string search,
            string category,
            int status,
            int page,
            int pageSize = 10)
        {
            ContractorListResultDto result = new ContractorListResultDto { Success = true };
            string safeCategory = string.IsNullOrWhiteSpace(category) ? "All" : category.Trim();
            int safeStatus = (status == 0 || status == 1) ? status : 2;
            int safePage = page < 1 ? 1 : page;
            int safePageSize = pageSize < 1 ? 10 : pageSize;

            try
            {
                DataTable dtStats = Contractor.GetStats();
                if (dtStats != null && dtStats.Rows.Count > 0)
                {
                    DataRow s = dtStats.Rows[0];
                    result.Stats.TotalContractors = ToInt(s["TotalContractors"]);
                    result.Stats.ActiveContractors = ToInt(s["ActiveContractors"]);
                    result.Stats.GstVerifiedCount = ToInt(s["GstVerifiedCount"]);
                    result.Stats.UniqueCategories = ToInt(s["UniqueCategories"]);
                    result.Stats.AvgRating = s["AvgRating"] == DBNull.Value ? 0m : Convert.ToDecimal(s["AvgRating"]);
                }

                result.TotalRecords = Contractor.GetFilteredCount(search, safeCategory, safeStatus);
                result.TotalPages = Math.Max(1, (int)Math.Ceiling(result.TotalRecords / (double)safePageSize));
                if (safePage > result.TotalPages) safePage = result.TotalPages;
                result.CurrentPage = safePage;

                DataTable dt = Contractor.GetList(search, safeCategory, safeStatus, safePage, safePageSize);
                if (dt != null && dt.Rows.Count > 0)
                {
                    foreach (DataRow r in dt.Rows)
                    {
                        string companyName = Convert.ToString(r["CompanyName"]) ?? string.Empty;
                        result.Items.Add(new ContractorItemDto
                        {
                            ContractorId = ToInt(r["ContractorId"]),
                            CompanyName = companyName,
                            Initials = GetInitials(companyName),
                            ContactPerson = Convert.ToString(r["ContactPerson"]) ?? string.Empty,
                            Category = Convert.ToString(r["Category"]) ?? string.Empty,
                            Phone = Convert.ToString(r["Phone"]) ?? string.Empty,
                            Email = Convert.ToString(r["Email"]) ?? string.Empty,
                            GSTIN = r["GSTIN"] == DBNull.Value ? string.Empty : Convert.ToString(r["GSTIN"]),
                            PANNumber = r["PANNumber"] == DBNull.Value ? string.Empty : Convert.ToString(r["PANNumber"]),
                            City = Convert.ToString(r["City"]) ?? string.Empty,
                            State = Convert.ToString(r["State"]) ?? string.Empty,
                            Rating = r["Rating"] == DBNull.Value ? 0m : Convert.ToDecimal(r["Rating"]),
                            LogoPath = r["LogoPath"] == DBNull.Value ? string.Empty : Convert.ToString(r["LogoPath"]),
                            LicenseDocPath = r["LicenseDocPath"] == DBNull.Value ? string.Empty : Convert.ToString(r["LicenseDocPath"]),
                            IsActive = r["IsActive"] != DBNull.Value && Convert.ToBoolean(r["IsActive"]),
                            CreatedAt = r["CreatedAt"] == DBNull.Value
                                ? "-"
                                : Convert.ToDateTime(r["CreatedAt"]).ToString("dd MMM yyyy")
                        });
                    }
                }
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetPagedList", ex);
                result.Success = false;
                result.Message = "Unable to load contractors. Check dbo.Errors for details.";
            }

            return result;
        }

        public static ContractorItemDto GetById(int contractorId)
        {
            if (contractorId <= 0) return null;

            try
            {
                Contractor c = new Contractor();
                if (!c.GetById(contractorId))
                    return null;

                return new ContractorItemDto
                {
                    ContractorId = c.ContractorId,
                    CompanyName = c.CompanyName,
                    Initials = GetInitials(c.CompanyName),
                    ContactPerson = c.ContactPerson,
                    Category = c.Category,
                    Phone = c.Phone,
                    Email = c.Email,
                    GSTIN = c.GSTIN,
                    PANNumber = c.PANNumber,
                    City = c.City,
                    State = c.State,
                    Address = c.Address,
                    Rating = c.Rating,
                    LogoPath = c.LogoPath,
                    LicenseDocPath = c.LicenseDocPath,
                    Notes = c.Notes,
                    IsActive = c.IsActive,
                    CreatedAt = c.CreatedAt == DateTime.MinValue ? "-" : c.CreatedAt.ToString("dd MMM yyyy")
                };
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetById", ex);
                return null;
            }
        }

        public static ContractorActionResultDto Save(ContractorSaveRequest req, int currentUserId)
        {
            ContractorActionResultDto res = new ContractorActionResultDto();
            if (req == null)
            {
                res.Message = "Invalid contractor request.";
                return res;
            }

            string company = Clean(req.CompanyName);
            string contact = Clean(req.ContactPerson);
            string category = Clean(req.Category);
            string phone = Regex.Replace(Clean(req.Phone), @"[\s-]", "");
            string email = Clean(req.Email).ToLowerInvariant();
            string gstin = Clean(req.GSTIN).ToUpperInvariant();
            string pan = Clean(req.PANNumber).ToUpperInvariant();
            string city = Clean(req.City);
            string state = Clean(req.State);
            string address = Clean(req.Address);
            string logoPath = Clean(req.LogoPath);
            string licensePath = Clean(req.LicenseDocPath);
            string notes = Clean(req.Notes);

            if (company.Length < 2 || company.Length > 150)
                res.FieldErrors["CompanyName"] = "Enter a company name (2 to 150 characters).";

            if (contact.Length < 2 || contact.Length > 120)
                res.FieldErrors["ContactPerson"] = "Enter a contact person name (2 to 120 characters).";

            if (!AllowedCategories.Contains(category, StringComparer.OrdinalIgnoreCase))
                res.FieldErrors["Category"] = "Select a valid trade category.";

            if (!RxPhone.IsMatch(phone))
                res.FieldErrors["Phone"] = "Enter a valid phone number (10 to 15 digits, optional leading +).";

            if (!RxEmail.IsMatch(email))
                res.FieldErrors["Email"] = "Enter a valid email address.";

            if (!string.IsNullOrEmpty(gstin) && !RxGstin.IsMatch(gstin))
                res.FieldErrors["GSTIN"] = "Enter a valid 15-character GSTIN (e.g., 03ABCDE1234F1Z5).";

            if (!string.IsNullOrEmpty(pan) && !RxPan.IsMatch(pan))
                res.FieldErrors["PANNumber"] = "Enter a valid 10-character PAN (e.g., ABCDE1234F).";

            if (!RxPlace.IsMatch(city))
                res.FieldErrors["City"] = "Enter a valid city name.";

            if (!RxPlace.IsMatch(state))
                res.FieldErrors["State"] = "Enter a valid state name.";

            if (req.Rating < 0m || req.Rating > 5m)
                res.FieldErrors["Rating"] = "Rating must be between 0.0 and 5.0.";

            if (!IsSafeUploadPath(logoPath))
                res.FieldErrors["LogoPath"] = "Invalid logo upload path.";

            if (!IsSafeUploadPath(licensePath))
                res.FieldErrors["LicenseDocPath"] = "Invalid license document path.";

            if (res.FieldErrors.Count > 0)
            {
                res.Message = "Please fix the highlighted fields.";
                return res;
            }

            try
            {
                bool isEdit = req.ContractorId > 0;
                Contractor model = new Contractor
                {
                    ContractorId = isEdit ? req.ContractorId : 0,
                    CompanyName = company,
                    ContactPerson = contact,
                    Category = AllowedCategories.First(c => c.Equals(category, StringComparison.OrdinalIgnoreCase)),
                    Phone = phone,
                    Email = email,
                    GSTIN = gstin,
                    PANNumber = pan,
                    City = city,
                    State = state,
                    Address = address,
                    Rating = Math.Round(req.Rating, 2),
                    LogoPath = logoPath,
                    LicenseDocPath = licensePath,
                    Notes = notes,
                    IsActive = req.IsActive,
                    CreatedByUserId = currentUserId
                };

                int code = isEdit ? model.Update() : model.Add();
                if (code == -1)
                {
                    res.FieldErrors["Email"] = "Another active contractor already uses this email.";
                    res.Message = "A contractor with this email already exists.";
                    return res;
                }

                if (code <= 0)
                {
                    res.Message = isEdit
                        ? "Contractor not found or could not be updated."
                        : "Could not save contractor. Check dbo.Errors for details.";
                    return res;
                }

                res.Success = true;
                res.ContractorId = code;
                res.Message = isEdit ? "Contractor updated successfully." : "Contractor created successfully.";
                return res;
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "Save", ex);
                res.Message = "Unexpected error while saving contractor.";
                return res;
            }
        }

        public static ContractorActionResultDto ToggleActive(int contractorId)
        {
            if (contractorId <= 0)
                return new ContractorActionResultDto { Message = "Invalid contractor ID." };

            bool ok = Contractor.ToggleActive(contractorId);
            return new ContractorActionResultDto
            {
                Success = ok,
                ContractorId = contractorId,
                Message = ok ? "Contractor status updated." : "Contractor not found."
            };
        }

        public static ContractorActionResultDto Delete(int contractorId)
        {
            if (contractorId <= 0)
                return new ContractorActionResultDto { Message = "Invalid contractor ID." };

            bool ok = Contractor.Delete(contractorId);
            return new ContractorActionResultDto
            {
                Success = ok,
                ContractorId = contractorId,
                Message = ok ? "Contractor removed." : "Contractor not found."
            };
        }

        private static bool IsSafeUploadPath(string path)
        {
            if (string.IsNullOrEmpty(path)) return true;
            if (path.Contains("..") || path.Contains(":")) return false;
            return path.StartsWith("/Uploads/", StringComparison.OrdinalIgnoreCase)
                || path.StartsWith("~/Uploads/", StringComparison.OrdinalIgnoreCase);
        }

        private static int ToInt(object val)
        {
            return val == DBNull.Value ? 0 : Convert.ToInt32(val);
        }

        private static string Clean(string val)
        {
            return string.IsNullOrWhiteSpace(val) ? string.Empty : val.Trim();
        }

        private static string GetInitials(string name)
        {
            string[] parts = (name ?? string.Empty)
                .Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries)
                .Take(2)
                .ToArray();

            if (parts.Length == 0) return "CV";
            if (parts.Length == 1) return parts[0].Substring(0, Math.Min(2, parts[0].Length)).ToUpperInvariant();
            return (parts[0][0].ToString() + parts[1][0].ToString()).ToUpperInvariant();
        }
    }
}