using System;
using System.Collections.Generic;
using System.Data;
using System.Globalization;
using System.Linq;
using System.Text.RegularExpressions;

namespace MyApplication01.Classes.Repository
{
    public class PracticeRecipientRequest
    {
        public string RecipientType { get; set; }
        public string Currency { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string JointFirstName { get; set; }
        public string JointLastName { get; set; }
        public string PhoneCode { get; set; }
        public string Phone { get; set; }
        public string Address { get; set; }
        public string City { get; set; }
        public string State { get; set; }
        public string PostCode { get; set; }
        public string DobDay { get; set; }
        public string DobMonth { get; set; }
        public string DobYear { get; set; }
        public string BusinessName { get; set; }
        public int OwnersCount { get; set; }
        public List<string> OwnerNames { get; set; }
        public string Relation { get; set; }
        public string AccountName { get; set; }
        public string AccountNumber { get; set; }
        public string BankName { get; set; }
        public string IfscCode { get; set; }
        public string BranchName { get; set; }
    }

    public class PracticeRecipientRowDto
    {
        public int PracticeRecipientId { get; set; }
        public string RecipientType { get; set; }
        public string Currency { get; set; }
        public string AccountName { get; set; }
        public string BusinessName { get; set; }
        public string OwnerNames { get; set; }
        public string Phone { get; set; }
        public string CityState { get; set; }
        public string AccountNumber { get; set; }
        public string BankName { get; set; }
        public string IfscCode { get; set; }
        public string BranchName { get; set; }
        public string Relation { get; set; }
        public string CreatedAt { get; set; }
    }

    public class PracticeRecipientSaveResultDto
    {
        public bool Success { get; set; }
        public string Message { get; set; }
        public Dictionary<string, string> FieldErrors { get; set; }
    }

    public class PracticeRecipientListResultDto
    {
        public bool Success { get; set; }
        public string Message { get; set; }
        public List<PracticeRecipientRowDto> Recipients { get; set; } = new List<PracticeRecipientRowDto>();
    }

    public class RepPracticeRecipient
    {
        private const string Filename = "RepPracticeRecipient.cs";

        private static readonly Regex RxType = new Regex(@"^(SomeoneElse|JointAccount|Business)$", RegexOptions.Compiled);
        private static readonly Regex RxCurrency = new Regex(@"^[A-Z]{3}$", RegexOptions.Compiled);
        private static readonly Regex RxName = new Regex(@"^[A-Za-z][A-Za-z\s'.-]{0,99}$", RegexOptions.Compiled);
        private static readonly Regex RxPlace = new Regex(@"^[A-Za-z][A-Za-z\s.-]{1,79}$", RegexOptions.Compiled);
        private static readonly Regex RxPhoneCode = new Regex(@"^\+[0-9]{1,4}$", RegexOptions.Compiled);
        private static readonly Regex RxPhone = new Regex(@"^[0-9]{7,15}$", RegexOptions.Compiled);
        private static readonly Regex RxAddress = new Regex(@"^[A-Za-z0-9\s,./#()-]{5,200}$", RegexOptions.Compiled);
        private static readonly Regex RxPostCode = new Regex(@"^[A-Za-z0-9\s-]{3,20}$", RegexOptions.Compiled);
        private static readonly Regex RxDobDay = new Regex(@"^(0?[1-9]|[12][0-9]|3[01])$", RegexOptions.Compiled);
        private static readonly Regex RxDobMonth = new Regex(@"^(0[1-9]|1[0-2])$", RegexOptions.Compiled);
        private static readonly Regex RxDobYear = new Regex(@"^(19|20)[0-9]{2}$", RegexOptions.Compiled);
        private static readonly Regex RxBizName = new Regex(@"^[A-Za-z0-9][A-Za-z0-9\s&.,'()/-]{1,149}$", RegexOptions.Compiled);
        private static readonly Regex RxAccountNo = new Regex(@"^[A-Za-z0-9]{6,34}$", RegexOptions.Compiled);
        private static readonly Regex RxIfsc = new Regex(@"^[A-Z]{4}0[A-Z0-9]{6}$", RegexOptions.Compiled);
        private static readonly Regex RxBranch = new Regex(@"^[A-Za-z0-9][A-Za-z0-9\s,.'()-]{1,119}$", RegexOptions.Compiled);

        private static readonly string[] PersonalRelations =
        {
            "Branch/Representative office", "Business Associate/Partner", "Child",
            "Creditor", "Customer", "Debtor", "Employee", "Ex-spouse",
            "Franchisee/Franchisor", "Friend", "Holding company", "Parent",
            "Relative", "Self", "Sibling", "Spouse", "Subsidiary company", "Supplier"
        };

        private static readonly string[] BusinessRelations =
        {
            "Supplier", "Contractor", "Vendor", "Business Partner",
            "Client", "Consultant", "Other"
        };

        public static PracticeRecipientSaveResultDto Save(PracticeRecipientRequest data, int userId, string actorRole)
        {
            if (data == null)
            {
                return new PracticeRecipientSaveResultDto
                {
                    Success = false,
                    Message = "Empty request received."
                };
            }

            Dictionary<string, string> errors = new Dictionary<string, string>();

            string recipientType = Clean(data.RecipientType);
            string currency = Clean(data.Currency).ToUpperInvariant();
            string firstName = Clean(data.FirstName);
            string lastName = Clean(data.LastName);
            string jointFirstName = Clean(data.JointFirstName);
            string jointLastName = Clean(data.JointLastName);
            string phoneCode = Clean(data.PhoneCode);
            string phone = Clean(data.Phone);
            string address = Clean(data.Address);
            string city = Clean(data.City);
            string state = Clean(data.State);
            string postCode = Clean(data.PostCode);
            string dobDay = Clean(data.DobDay);
            string dobMonth = Clean(data.DobMonth);
            string dobYear = Clean(data.DobYear);
            string businessName = Clean(data.BusinessName);
            int ownersCount = data.OwnersCount;
            string relation = Clean(data.Relation);
            string accountNumber = Clean(data.AccountNumber);
            string bankName = Clean(data.BankName);
            string ifscCode = Clean(data.IfscCode).ToUpperInvariant();
            string branchName = Clean(data.BranchName);

            if (!RxType.IsMatch(recipientType))
            {
                return new PracticeRecipientSaveResultDto
                {
                    Success = false,
                    Message = "Invalid recipient type."
                };
            }

            if (!RxCurrency.IsMatch(currency))
                errors["Currency"] = "Select a valid 3-letter currency code.";

            if (!RxName.IsMatch(firstName) || firstName.Length > 100)
                errors["FirstName"] = "Enter a valid first & middle name (letters only, no numbers).";

            if (!RxName.IsMatch(lastName) || lastName.Length > 80)
                errors["LastName"] = "Enter a valid last name (letters only, max 80 characters).";

            if (recipientType == "JointAccount")
            {
                if (!RxName.IsMatch(jointFirstName) || jointFirstName.Length > 100)
                    errors["JointFirstName"] = "Enter a valid joint holder first & middle name (no numbers).";

                if (!RxName.IsMatch(jointLastName) || jointLastName.Length > 80)
                    errors["JointLastName"] = "Enter a valid joint holder last name (max 80 characters).";
            }
            else
            {
                jointFirstName = null;
                jointLastName = null;
            }

            if (!RxPhoneCode.IsMatch(phoneCode) || !RxPhone.IsMatch(phone))
                errors["Phone"] = "Enter a valid phone number (7 to 15 digits).";

            if (!RxAddress.IsMatch(address))
                errors["Address"] = "Enter a valid address (5 to 200 characters).";

            if (!RxPlace.IsMatch(city))
                errors["City"] = "Enter a valid city name (letters only, no numbers).";

            if (!RxPlace.IsMatch(state))
                errors["State"] = "Enter a valid state name (letters only, no numbers).";

            if (!RxPostCode.IsMatch(postCode))
                errors["PostCode"] = "Enter a valid post code (3 to 20 characters).";

            DateTime? dobDate = null;
            if (!string.IsNullOrEmpty(dobDay) || !string.IsNullOrEmpty(dobMonth) || !string.IsNullOrEmpty(dobYear))
            {
                int d, m, y;
                bool validFormat = RxDobDay.IsMatch(dobDay) && RxDobMonth.IsMatch(dobMonth) && RxDobYear.IsMatch(dobYear);
                if (!validFormat
                    || !int.TryParse(dobDay, out d)
                    || !int.TryParse(dobMonth, out m)
                    || !int.TryParse(dobYear, out y)
                    || d > DateTime.DaysInMonth(y, m))
                {
                    errors["Dob"] = "Enter a valid Date of Birth (DD, Month, YYYY) or leave blank.";
                }
                else
                {
                    DateTime parsed = new DateTime(y, m, d);
                    if (parsed < new DateTime(1900, 1, 1) || parsed > DateTime.Today)
                        errors["Dob"] = "Date of Birth must be between 1900 and today.";
                    else
                        dobDate = parsed;
                }
            }

            string ownerNamesJoined = null;
            if (recipientType == "Business")
            {
                if (!RxBizName.IsMatch(businessName))
                    errors["BusinessName"] = "Enter a valid business name (2 to 150 characters).";

                if (ownersCount < 1 || ownersCount > 5)
                {
                    errors["OwnersCount"] = "Number of owners must be between 1 and 5.";
                }
                else
                {
                    List<string> rawOwners = data.OwnerNames ?? new List<string>();
                    List<string> cleanOwners = new List<string>();

                    for (int i = 0; i < ownersCount; i++)
                    {
                        string owner = i < rawOwners.Count ? Clean(rawOwners[i]) : string.Empty;
                        if (!RxName.IsMatch(owner))
                            errors["Owner" + (i + 1)] = "Enter a valid owner name (letters only, no numbers).";
                        else
                            cleanOwners.Add(owner);
                    }

                    if (cleanOwners.Count == ownersCount)
                    {
                        ownerNamesJoined = string.Join(", ", cleanOwners);
                        if (ownerNamesJoined.Length > 600)
                            errors["Owner1"] = "Combined owner names exceed 600 characters.";
                    }
                }
            }
            else
            {
                businessName = null;
                ownersCount = 0;
            }

            string[] allowedRelations = recipientType == "Business" ? BusinessRelations : PersonalRelations;
            string matchedRelation = allowedRelations.FirstOrDefault(
                r => r.Equals(relation, StringComparison.OrdinalIgnoreCase));

            if (matchedRelation == null)
                errors["Relation"] = "Please select a valid relation to beneficiary.";
            else
                relation = matchedRelation;

            // Compute AccountName on the server rather than trusting the readonly client field
            string primaryFull = JoinName(firstName, lastName);
            string accountName = recipientType == "JointAccount"
                ? primaryFull + " & " + JoinName(jointFirstName, jointLastName)
                : primaryFull;

            if (string.IsNullOrWhiteSpace(accountName) || accountName.Length > 400)
                errors["AccountName"] = "Account name is required and must be 400 characters or fewer.";

            if (!RxAccountNo.IsMatch(accountNumber))
                errors["AccountNumber"] = "Enter a valid account number (6 to 34 letters/digits).";

            if (!string.IsNullOrEmpty(bankName))
            {
                if (bankName.Length > 100)
                    errors["BankName"] = "Bank name must be 100 characters or fewer.";

                if (!RxIfsc.IsMatch(ifscCode))
                    errors["IfscCode"] = "Enter a valid 11-character IFSC code (e.g. SBIN0001234).";

                if (!RxBranch.IsMatch(branchName))
                    errors["BranchName"] = "Enter a valid branch name (2 to 120 characters).";
            }
            else
            {
                bankName = null;
                ifscCode = null;
                branchName = null;
            }

            if (errors.Count > 0)
            {
                return new PracticeRecipientSaveResultDto
                {
                    Success = false,
                    Message = "Please fix the highlighted fields before continuing.",
                    FieldErrors = errors
                };
            }

            try
            {
                int newId = new PracticeRecipientData().InsertPracticeRecipient(
                    userId, recipientType, currency,
                    firstName, lastName, jointFirstName, jointLastName,
                    phoneCode, phone, address, city, state, postCode, dobDate,
                    businessName, ownersCount, ownerNamesJoined, relation,
                    accountName, accountNumber, bankName, ifscCode, branchName);

                if (newId <= 0)
                {
                    return new PracticeRecipientSaveResultDto
                    {
                        Success = false,
                        Message = "Could not save recipient record."
                    };
                }

                RepAudit.Log(
                    userId,
                    actorRole,
                    "PRACTICE_RECIPIENT_ADDED",
                    "Recipients",
                    newId.ToString(),
                    "Added practice recipient (" + recipientType + ", A/C " + MaskAccount(accountNumber) + ").");

                return new PracticeRecipientSaveResultDto
                {
                    Success = true,
                    Message = "Recipient saved successfully (Ref #" + newId + ")."
                };
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "Save", ex);
                return new PracticeRecipientSaveResultDto
                {
                    Success = false,
                    Message = "Unable to save recipient right now. Check dbo.Errors for details."
                };
            }
        }

        public static PracticeRecipientListResultDto GetByUser(int userId)
        {
            PracticeRecipientListResultDto result = new PracticeRecipientListResultDto { Success = true };

            try
            {
                DataTable dt = new PracticeRecipientData().GetPracticeRecipientsByUser(userId);
                if (dt != null)
                {
                    foreach (DataRow r in dt.Rows)
                    {
                        string phoneCode = ReadStr(r, "PhoneCode");
                        string phone = ReadStr(r, "Phone");
                        string city = ReadStr(r, "City");
                        string state = ReadStr(r, "State");

                        result.Recipients.Add(new PracticeRecipientRowDto
                        {
                            PracticeRecipientId = ToInt(r, "PracticeRecipientId"),
                            RecipientType = ReadStr(r, "RecipientType"),
                            Currency = ReadStr(r, "Currency"),
                            AccountName = ReadStr(r, "AccountName"),
                            BusinessName = ReadStr(r, "BusinessName"),
                            OwnerNames = ReadStr(r, "OwnerNames"),
                            Phone = string.IsNullOrEmpty(phoneCode) ? phone : (phoneCode + " " + phone),
                            CityState = !string.IsNullOrEmpty(city) && !string.IsNullOrEmpty(state)
                                ? city + ", " + state
                                : city + state,
                            AccountNumber = ReadStr(r, "AccountNumber"),
                            BankName = ReadStr(r, "BankName"),
                            IfscCode = ReadStr(r, "IfscCode"),
                            BranchName = ReadStr(r, "BranchName"),
                            Relation = ReadStr(r, "Relation"),
                            CreatedAt = FormatDate(r, "CreatedAt")
                        });
                    }
                }
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetByUser", ex);
                result.Success = false;
                result.Message = "Unable to load practice recipients. Check dbo.Errors for details.";
            }

            return result;
        }

        private static string Clean(string val)
        {
            return (val ?? string.Empty).Trim();
        }

        private static string JoinName(string first, string last)
        {
            string combined = (Clean(first) + " " + Clean(last)).Trim();
            return Regex.Replace(combined, @"\s+", " ");
        }

        private static string MaskAccount(string acct)
        {
            if (string.IsNullOrEmpty(acct) || acct.Length <= 4)
                return "****";
            return new string('*', acct.Length - 4) + acct.Substring(acct.Length - 4);
        }

        private static int ToInt(DataRow r, string col)
        {
            return r.Table.Columns.Contains(col) && r[col] != DBNull.Value
                ? Convert.ToInt32(r[col])
                : 0;
        }

        private static string ReadStr(DataRow r, string col)
        {
            return r.Table.Columns.Contains(col) && r[col] != DBNull.Value
                ? Convert.ToString(r[col]).Trim()
                : string.Empty;
        }

        private static string FormatDate(DataRow r, string col)
        {
            if (!r.Table.Columns.Contains(col) || r[col] == DBNull.Value)
                return "-";
            return Convert.ToDateTime(r[col]).ToString("dd MMM yyyy HH:mm", CultureInfo.InvariantCulture);
        }
    }
}