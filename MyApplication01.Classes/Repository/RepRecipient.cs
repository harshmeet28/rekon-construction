using System;
using System.Collections.Generic;
using System.Data;
using System.Globalization;
using System.Text.RegularExpressions;

namespace MyApplication01.Classes.Repository
{
    public class RecipientRequest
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

    public class RecipientListItemDto
    {
        public int RecipientId { get; set; }
        public string RecipientType { get; set; }
        public string Currency { get; set; }
        public string AccountName { get; set; }
        public string Phone { get; set; }
        public string CityState { get; set; }
        public string BusinessName { get; set; }
        public string OwnerNames { get; set; }
        public string Relation { get; set; }
        public string AccountNumber { get; set; }
        public string BankName { get; set; }
        public string IfscCode { get; set; }
        public string BranchName { get; set; }
        public string CreatedAt { get; set; }
    }

    public class RecipientSaveResultDto
    {
        public bool Success { get; set; }
        public int RecipientId { get; set; }
        public string Message { get; set; }
        public Dictionary<string, string> FieldErrors { get; set; }
    }

    public class RecipientListResultDto
    {
        public bool Success { get; set; }
        public string Message { get; set; }
        public List<RecipientListItemDto> Recipients { get; set; } = new List<RecipientListItemDto>();
    }

    public class RepRecipient
    {
        private const string Filename = "RepRecipient.cs";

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

        public static RecipientSaveResultDto Save(RecipientRequest data, int currentUserId, string actorRole)
        {
            if (data == null)
            {
                return new RecipientSaveResultDto
                {
                    Success = false,
                    Message = "Invalid request data."
                };
            }

            Dictionary<string, string> errors = Validate(data);
            if (errors.Count > 0)
            {
                return new RecipientSaveResultDto
                {
                    Success = false,
                    Message = "Please fix the highlighted fields.",
                    FieldErrors = errors
                };
            }

            string type = Clean(data.RecipientType);
            string firstName = Clean(data.FirstName);
            string lastName = Clean(data.LastName);
            string jointFirst = type == "JointAccount" ? Clean(data.JointFirstName) : string.Empty;
            string jointLast = type == "JointAccount" ? Clean(data.JointLastName) : string.Empty;
            string ownerNames = string.Empty;

            if (type == "Business" && data.OwnerNames != null)
            {
                List<string> cleanedOwners = new List<string>();
                for (int i = 0; i < data.OwnersCount && i < data.OwnerNames.Count; i++)
                {
                    cleanedOwners.Add(Clean(data.OwnerNames[i]));
                }
                ownerNames = string.Join(", ", cleanedOwners);
            }

            string bankName = Clean(data.BankName);
            string accountNumber = Clean(data.AccountNumber);
            string accountName = BuildAccountName(type, firstName, lastName, jointFirst, jointLast);
            string currency = Clean(data.Currency).ToUpperInvariant();

            Recipient model = new Recipient
            {
                CreatedByUserId = currentUserId,
                RecipientType = type,
                Currency = currency,
                FirstName = firstName,
                LastName = lastName,
                JointFirstName = jointFirst,
                JointLastName = jointLast,
                PhoneCode = Clean(data.PhoneCode),
                Phone = Clean(data.Phone),
                Address = Clean(data.Address),
                City = Clean(data.City),
                State = Clean(data.State),
                PostCode = Clean(data.PostCode),
                DateOfBirth = ParseDob(Clean(data.DobDay), Clean(data.DobMonth), Clean(data.DobYear)),
                BusinessName = type == "Business" ? Clean(data.BusinessName) : string.Empty,
                OwnersCount = type == "Business" ? (int?)data.OwnersCount : null,
                OwnerNames = ownerNames,
                Relation = Clean(data.Relation),
                AccountName = accountName,
                AccountNumber = accountNumber,
                BankName = bankName,
                IfscCode = string.IsNullOrEmpty(bankName) ? string.Empty : Clean(data.IfscCode).ToUpperInvariant(),
                BranchName = string.IsNullOrEmpty(bankName) ? string.Empty : Clean(data.BranchName)
            };

            try
            {
                int newId = model.Insert();

                RepAudit.Log(
                    currentUserId,
                    actorRole,
                    "RECIPIENT_CREATED",
                    "Recipients",
                    newId.ToString(),
                    $"Added {type} recipient \"{accountName}\" ({currency}, Acct {MaskAccountNumber(accountNumber)}).");

                return new RecipientSaveResultDto
                {
                    Success = true,
                    RecipientId = newId,
                    Message = "Recipient saved successfully."
                };
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "Save", ex);
                return new RecipientSaveResultDto
                {
                    Success = false,
                    Message = "Database error while saving recipient. Check dbo.Errors for details."
                };
            }
        }

        public static RecipientListResultDto GetByUser(int currentUserId)
        {
            RecipientListResultDto result = new RecipientListResultDto { Success = true };

            try
            {
                DataTable dt = Recipient.GetByUser(currentUserId);
                if (dt != null && dt.Rows.Count > 0)
                {
                    foreach (DataRow r in dt.Rows)
                    {
                        result.Recipients.Add(new RecipientListItemDto
                        {
                            RecipientId = r["RecipientId"] == DBNull.Value ? 0 : Convert.ToInt32(r["RecipientId"]),
                            RecipientType = ReadStr(r, "RecipientType"),
                            Currency = ReadStr(r, "Currency"),
                            AccountName = ReadStr(r, "AccountName"),
                            Phone = (ReadStr(r, "PhoneCode") + " " + ReadStr(r, "Phone")).Trim(),
                            CityState = ReadStr(r, "City") + ", " + ReadStr(r, "State"),
                            BusinessName = ReadStr(r, "BusinessName"),
                            OwnerNames = ReadStr(r, "OwnerNames"),
                            Relation = ReadStr(r, "Relation"),
                            AccountNumber = ReadStr(r, "AccountNumber"),
                            BankName = ReadStr(r, "BankName"),
                            IfscCode = ReadStr(r, "IfscCode"),
                            BranchName = ReadStr(r, "BranchName"),
                            CreatedAt = r["CreatedAt"] == DBNull.Value
                                ? "-"
                                : Convert.ToDateTime(r["CreatedAt"]).ToString("dd MMM yyyy")
                        });
                    }
                }
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetByUser", ex);
                result.Success = false;
                result.Message = "Failed to load recipients. Check dbo.Errors for details.";
            }

            return result;
        }

        private static Dictionary<string, string> Validate(RecipientRequest d)
        {
            Dictionary<string, string> errors = new Dictionary<string, string>();

            string type = Clean(d.RecipientType);
            string currency = Clean(d.Currency).ToUpperInvariant();
            string firstName = Clean(d.FirstName);
            string lastName = Clean(d.LastName);
            string jointFirst = Clean(d.JointFirstName);
            string jointLast = Clean(d.JointLastName);
            string phoneCode = Clean(d.PhoneCode);
            string phone = Clean(d.Phone);
            string address = Clean(d.Address);
            string city = Clean(d.City);
            string state = Clean(d.State);
            string postCode = Clean(d.PostCode);
            string dobDay = Clean(d.DobDay);
            string dobMonth = Clean(d.DobMonth);
            string dobYear = Clean(d.DobYear);
            string businessName = Clean(d.BusinessName);
            string relation = Clean(d.Relation);
            string accountNumber = Clean(d.AccountNumber);
            string bankName = Clean(d.BankName);
            string ifscCode = Clean(d.IfscCode).ToUpperInvariant();
            string branchName = Clean(d.BranchName);

            if (!RxType.IsMatch(type))
            {
                errors["Currency"] = "Invalid recipient type.";
                return errors;
            }

            if (!RxCurrency.IsMatch(currency))
                errors["Currency"] = "Invalid currency code.";

            if (!RxName.IsMatch(firstName))
                errors["FirstName"] = "Enter a valid first & middle name (letters only, no numbers).";

            if (!RxName.IsMatch(lastName))
                errors["LastName"] = "Enter a valid last name (letters only, no numbers).";

            if (type == "JointAccount")
            {
                if (!RxName.IsMatch(jointFirst))
                    errors["JointFirstName"] = "Enter a valid joint holder first & middle name (no numbers).";

                if (!RxName.IsMatch(jointLast))
                    errors["JointLastName"] = "Enter a valid joint holder last name (no numbers).";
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

            if (!string.IsNullOrEmpty(dobDay) || !string.IsNullOrEmpty(dobMonth) || !string.IsNullOrEmpty(dobYear))
            {
                if (!RxDobDay.IsMatch(dobDay) || !RxDobMonth.IsMatch(dobMonth) || !RxDobYear.IsMatch(dobYear) || !ParseDob(dobDay, dobMonth, dobYear).HasValue)
                    errors["Dob"] = "Enter a valid Date of Birth (DD, Month, YYYY) or leave blank.";
            }

            if (type == "Business")
            {
                if (!RxBizName.IsMatch(businessName))
                    errors["BusinessName"] = "Enter a valid business name (2 to 150 characters).";

                if (d.OwnersCount < 1 || d.OwnersCount > 5)
                {
                    errors["OwnersCount"] = "Number of owners must be between 1 and 5.";
                }
                else
                {
                    List<string> owners = d.OwnerNames ?? new List<string>();
                    for (int i = 0; i < d.OwnersCount; i++)
                    {
                        string ownerName = i < owners.Count ? Clean(owners[i]) : string.Empty;
                        if (!RxName.IsMatch(ownerName))
                            errors["Owner" + (i + 1)] = "Enter a valid owner name (letters only, no numbers).";
                    }
                }
            }

            if (string.IsNullOrEmpty(relation))
                errors["Relation"] = "Please select a relation to beneficiary.";

            string computedAccountName = BuildAccountName(type, firstName, lastName, jointFirst, jointLast);
            if (string.IsNullOrEmpty(computedAccountName))
                errors["AccountName"] = "Account name is required.";

            if (!RxAccountNo.IsMatch(accountNumber))
                errors["AccountNumber"] = "Enter a valid account number (6 to 34 letters/digits).";

            if (!string.IsNullOrEmpty(bankName))
            {
                if (!RxIfsc.IsMatch(ifscCode))
                    errors["IfscCode"] = "Enter a valid 11-character IFSC code (e.g. SBIN0001234).";

                if (!RxBranch.IsMatch(branchName))
                    errors["BranchName"] = "Enter a valid branch name (2 to 120 characters).";
            }

            return errors;
        }

        private static DateTime? ParseDob(string day, string month, string year)
        {
            if (string.IsNullOrEmpty(day) || string.IsNullOrEmpty(month) || string.IsNullOrEmpty(year))
                return null;

            string dateStr = year.PadLeft(4, '0') + "-" + month.PadLeft(2, '0') + "-" + day.PadLeft(2, '0');
            DateTime parsedDob;
            if (!DateTime.TryParseExact(dateStr, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out parsedDob))
                return null;

            if (parsedDob.Year < 1900 || parsedDob > DateTime.Today)
                return null;

            return parsedDob;
        }

        private static string BuildAccountName(string type, string first, string last, string jointFirst, string jointLast)
        {
            string primary = Regex.Replace((first + " " + last).Trim(), @"\s+", " ");
            if (type != "JointAccount") return primary;

            string joint = Regex.Replace((jointFirst + " " + jointLast).Trim(), @"\s+", " ");
            if (!string.IsNullOrEmpty(primary) && !string.IsNullOrEmpty(joint))
                return primary + " & " + joint;

            return !string.IsNullOrEmpty(primary) ? primary : joint;
        }

        private static string MaskAccountNumber(string acctNo)
        {
            if (string.IsNullOrEmpty(acctNo)) return "****";
            if (acctNo.Length <= 4) return new string('*', acctNo.Length);
            return "****" + acctNo.Substring(acctNo.Length - 4);
        }

        private static string ReadStr(DataRow r, string col)
        {
            return r[col] == DBNull.Value ? string.Empty : Convert.ToString(r[col]);
        }

        private static string Clean(string val)
        {
            return string.IsNullOrWhiteSpace(val) ? string.Empty : val.Trim();
        }
    }
}