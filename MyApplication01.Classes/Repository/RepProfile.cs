using System;
using System.Text.RegularExpressions;

namespace MyApplication01.Classes.Repository
{
    public class RepProfile
    {
        private const string Filename = "RepProfile.cs";

        public static string SaveProfile(UserProfile profile, string role)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(profile.FullName) || profile.FullName.Trim().Length < 2)
                    return "Full name must be at least 2 characters.";

                if (!Regex.IsMatch(profile.PhoneNumber ?? "", @"^[6-9]\d{9}$"))
                    return "Enter a valid 10-digit Indian mobile number.";

                if (string.IsNullOrEmpty(profile.Gender))
                    return "Please select gender.";

                if (!profile.DateOfBirth.HasValue || profile.DateOfBirth.Value > DateTime.UtcNow.AddYears(-16))
                    return "Enter a valid date of birth (minimum age 16).";

                if ((profile.AddressLine ?? "").Trim().Length < 5 || (profile.City ?? "").Trim().Length < 2 || string.IsNullOrEmpty(profile.State))
                    return "Complete address, city, and state are required.";

                if (!Regex.IsMatch(profile.Pincode ?? "", @"^\d{6}$"))
                    return "Enter a valid 6-digit PIN code.";

                string pan = (profile.PanNumber ?? "").Trim().ToUpperInvariant();
                if (!string.IsNullOrEmpty(pan) && !Regex.IsMatch(pan, @"^[A-Z]{5}[0-9]{4}[A-Z]$"))
                    return "Invalid PAN number format (e.g., ABCDE1234F).";
                profile.PanNumber = pan;

                string gstin = (profile.GstinNumber ?? "").Trim().ToUpperInvariant();
                if (!string.IsNullOrEmpty(gstin) && !Regex.IsMatch(gstin, @"^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]$"))
                    return "Invalid 15-character GSTIN format.";
                profile.GstinNumber = gstin;

                if (role.Equals("Employee", StringComparison.OrdinalIgnoreCase))
                {
                    if (string.IsNullOrWhiteSpace(profile.EmployeeCode) ||
                        string.IsNullOrWhiteSpace(profile.Department) ||
                        string.IsNullOrWhiteSpace(profile.Designation))
                        return "Employee code, department, and designation are required.";
                }
                else if (role.Equals("Agent", StringComparison.OrdinalIgnoreCase))
                {
                    if (string.IsNullOrWhiteSpace(profile.AgencyName) ||
                        string.IsNullOrWhiteSpace(profile.ReraLicenseNo) ||
                        !profile.ExperienceYears.HasValue || profile.ExperienceYears < 0 || profile.ExperienceYears > 60)
                        return "Agency name, RERA/Broker license, and valid experience years (0-60) are required.";
                }
                else if (role.Equals("Customer", StringComparison.OrdinalIgnoreCase))
                {
                    if (string.IsNullOrWhiteSpace(profile.PreferredCategory) ||
                        !profile.PreferredBudgetINR.HasValue || profile.PreferredBudgetINR < 100000)
                        return "Preferred project type and estimated budget (min ₹1,00,000) are required.";
                }

                profile.CompletionPercent = CalculateCompletionPercent(profile, role);

                return profile.Save()
                    ? "success"
                    : "Could not save profile right now. Please try again.";
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "SaveProfile", ex);
                return "An unexpected error occurred while saving your profile.";
            }
        }

        private static int CalculateCompletionPercent(UserProfile p, string role)
        {
            int total = 8;
            int done = 0;

            if (!string.IsNullOrWhiteSpace(p.FullName)) done++;
            if (!string.IsNullOrWhiteSpace(p.PhoneNumber)) done++;
            if (!string.IsNullOrWhiteSpace(p.Gender)) done++;
            if (p.DateOfBirth.HasValue) done++;
            if (!string.IsNullOrWhiteSpace(p.AddressLine)) done++;
            if (!string.IsNullOrWhiteSpace(p.City)) done++;
            if (!string.IsNullOrWhiteSpace(p.State)) done++;
            if (!string.IsNullOrWhiteSpace(p.Pincode)) done++;

            if (role.Equals("Employee", StringComparison.OrdinalIgnoreCase))
            {
                total += 3;
                if (!string.IsNullOrWhiteSpace(p.EmployeeCode)) done++;
                if (!string.IsNullOrWhiteSpace(p.Department)) done++;
                if (!string.IsNullOrWhiteSpace(p.Designation)) done++;
            }
            else if (role.Equals("Agent", StringComparison.OrdinalIgnoreCase))
            {
                total += 3;
                if (!string.IsNullOrWhiteSpace(p.AgencyName)) done++;
                if (!string.IsNullOrWhiteSpace(p.ReraLicenseNo)) done++;
                if (p.ExperienceYears.HasValue) done++;
            }
            else if (role.Equals("Customer", StringComparison.OrdinalIgnoreCase))
            {
                total += 2;
                if (!string.IsNullOrWhiteSpace(p.PreferredCategory)) done++;
                if (p.PreferredBudgetINR.HasValue) done++;
            }

            return (int)Math.Round((done * 100.0) / total);
        }
    }
}