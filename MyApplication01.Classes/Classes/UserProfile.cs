using System;
using System.Collections;
using System.Data;

namespace MyApplication01.Classes
{
    public class UserProfile
    {
        private const string Filename = "UserProfile.cs";

        public int UserId { get; set; }
        public string FullName { get; set; }
        public string Email { get; set; }
        public string Role { get; set; }
        public string PhoneNumber { get; set; }
        public string PhotoPath { get; set; }
        public string Gender { get; set; }
        public DateTime? DateOfBirth { get; set; }
        public string AddressLine { get; set; }
        public string City { get; set; }
        public string State { get; set; }
        public string Pincode { get; set; }
        public string PanNumber { get; set; }
        public string GstinNumber { get; set; }
        public string Bio { get; set; }
        public string EmployeeCode { get; set; }
        public string Department { get; set; }
        public string Designation { get; set; }
        public string AgencyName { get; set; }
        public string ReraLicenseNo { get; set; }
        public int? ExperienceYears { get; set; }
        public string PreferredCategory { get; set; }
        public decimal? PreferredBudgetINR { get; set; }
        public int CompletionPercent { get; set; }

        public bool GetRecord()
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable { { "@UserId", UserId } };
                DataTable dt = db.GetDataFromStoredProcedure("dbo.sp_GetUserProfile", ht);

                if (dt == null || dt.Rows.Count == 0)
                    return false;

                DataRow r = dt.Rows[0];
                FullName = Convert.ToString(r["FullName"]);
                Role = Convert.ToString(r["Role"]);
                Email = Convert.ToString(r["Email"]);
                PhoneNumber = Convert.ToString(r["PhoneNumber"]);
                PhotoPath = r["PhotoPath"] == DBNull.Value ? null : Convert.ToString(r["PhotoPath"]);
                Gender = r["Gender"] == DBNull.Value ? "" : Convert.ToString(r["Gender"]);
                DateOfBirth = r["DateOfBirth"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["DateOfBirth"]);
                AddressLine = r["AddressLine"] == DBNull.Value ? "" : Convert.ToString(r["AddressLine"]);
                City = r["City"] == DBNull.Value ? "" : Convert.ToString(r["City"]);
                State = r["State"] == DBNull.Value ? "" : Convert.ToString(r["State"]);
                Pincode = r["Pincode"] == DBNull.Value ? "" : Convert.ToString(r["Pincode"]);
                PanNumber = r["PanNumber"] == DBNull.Value ? "" : Convert.ToString(r["PanNumber "]);
                GstinNumber = r["GstinNumber"] == DBNull.Value ? "" : Convert.ToString(r["GstinNumber"]);
                Bio = r["Bio"] == DBNull.Value ? "" : Convert.ToString(r["Bio"]);
                EmployeeCode = r["EmployeeCode"] == DBNull.Value ? "" : Convert.ToString(r["EmployeeCode"]);
                Department = r["Department"] == DBNull.Value ? "" : Convert.ToString(r["Department"]);
                Designation = r["Designation"] == DBNull.Value ? "" : Convert.ToString(r["Designation"]);
                AgencyName = r["AgencyName"] == DBNull.Value ? "" : Convert.ToString(r["AgencyName"]);
                ReraLicenseNo = r["ReraLicenseNo"] == DBNull.Value ? "" : Convert.ToString(r["ReraLicenseNo"]);
                ExperienceYears = r["ExperienceYears"] == DBNull.Value ? (int?)null : Convert.ToInt32(r["ExperienceYears"]);
                PreferredCategory = r["PreferredCategory"] == DBNull.Value ? "" : Convert.ToString(r["PreferredCategory"]);
                PreferredBudgetINR = r["PreferredBudgetINR"] == DBNull.Value ? (decimal?)null : Convert.ToDecimal(r["PreferredBudgetINR"]);
                CompletionPercent = Convert.ToInt32(r["CompletionPercent"]);    
                return true;
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetRecord", ex);
                return false;
            }
        }

        public bool Save()
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable
                {
                    { "@UserId", UserId },
                    { "@FullName", FullName },
                    { "@PhoneNumber", PhoneNumber },
                    { "@PhotoPath", (object)PhotoPath ?? DBNull.Value },
                    { "@Gender", Gender },
                    { "@DateOfBirth", DateOfBirth.Value },
                    { "@AddressLine", AddressLine },
                    { "@City", City },
                    { "@State", State },
                    { "@Pincode", Pincode },
                    { "@PanNumber", string.IsNullOrEmpty(PanNumber) ? (object)DBNull.Value : PanNumber },
                    { "@GstinNumber", string.IsNullOrEmpty(GstinNumber) ? (object)DBNull.Value : GstinNumber },
                    { "@Bio", string.IsNullOrEmpty(Bio) ? (object)DBNull.Value : Bio },
                    { "@EmployeeCode", string.IsNullOrWhiteSpace(EmployeeCode) ? (object)DBNull.Value : EmployeeCode.Trim() },
                    { "@Department", string.IsNullOrWhiteSpace(Department) ? (object)DBNull.Value : Department.Trim() },
                    { "@Designation", string.IsNullOrWhiteSpace(Designation) ? (object)DBNull.Value : Designation.Trim() },
                    { "@AgencyName", string.IsNullOrWhiteSpace(AgencyName) ? (object)DBNull.Value : AgencyName.Trim() },
                    { "@ReraLicenseNo", string.IsNullOrWhiteSpace(ReraLicenseNo) ? (object)DBNull.Value : ReraLicenseNo.Trim() },
                    { "@ExperienceYears", (object)ExperienceYears ?? DBNull.Value },
                    { "@PreferredCategory", string.IsNullOrWhiteSpace(PreferredCategory) ? (object)DBNull.Value : PreferredCategory.Trim() },
                    { "@PreferredBudgetINR", (object)PreferredBudgetINR ?? DBNull.Value },
                    { "@CompletionPercent", CompletionPercent }
                };

                string result = db.ExecuteProcedureGetReturnValue("dbo.sp_UpsertUserProfile", ht);
                return !string.IsNullOrEmpty(result) && result != "0";
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "Save", ex);
                return false;
            }
        }
    }
}