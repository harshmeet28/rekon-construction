using System;
using System.Data;
using System.Globalization;

namespace MyApplication01.Classes.Repository
{
    public class StoreActionResultDto
    {
        public bool Success { get; set; }
        public string Message { get; set; }
    }

    public class RepStore
    {
        private const string Filename = "RepStore.cs";
        private static readonly CultureInfo InrCulture = new CultureInfo("en-IN");

        public static DataTable GetCategories()
        {
            return new PortalData().GetProjectCategories() ?? new DataTable();
        }

        public static DataTable GetProjects(int categoryId, string searchTerm)
        {
            string cleanSearch = string.IsNullOrWhiteSpace(searchTerm) ? null : searchTerm.Trim();
            if (cleanSearch != null && cleanSearch.Length > 120)
                cleanSearch = cleanSearch.Substring(0, 120);

            return new PortalData().GetArchitectureProjects(categoryId > 0 ? categoryId : 0, cleanSearch)
                ?? new DataTable();
        }

        public static StoreActionResultDto AddProjectToCart(int userId, string actorRole, int projectId)
        {
            if (projectId <= 0)
            {
                return new StoreActionResultDto
                {
                    Success = false,
                    Message = "Invalid project selected."
                };
            }

            try
            {
                RepOrders.AddItemToCart(userId, "Project", projectId, null, null, false);
                RepAudit.Log(
                    userId,
                    actorRole,
                    "PROJECT_ADDED_TO_CART",
                    "Projects",
                    projectId.ToString(),
                    "Added architecture project #" + projectId + " booking to cart.");

                return new StoreActionResultDto
                {
                    Success = true,
                    Message = "Project booking added to your cart!"
                };
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "AddProjectToCart", ex);
                return new StoreActionResultDto
                {
                    Success = false,
                    Message = ex.Message
                };
            }
        }

        public static DataTable GetUserBookings(int userId)
        {
            return new PortalData().GetUserBookings(userId) ?? new DataTable();
        }

        public static StoreActionResultDto UpdateBookingDecision(
            int bookingId,
            int userId,
            string actorRole,
            string action)
        {
            if (bookingId <= 0)
                return new StoreActionResultDto { Success = false, Message = "Invalid booking ID." };

            bool isProceed = string.Equals(action, "Proceed", StringComparison.OrdinalIgnoreCase);
            bool isCancel = string.Equals(action, "Cancel", StringComparison.OrdinalIgnoreCase);
            if (!isProceed && !isCancel)
                return new StoreActionResultDto { Success = false, Message = "Unsupported booking action." };

            string canonicalAction = isProceed ? "Proceed" : "Cancel";

            try
            {
                DataTable dt = new PortalData().UpdateBookingDecision(bookingId, userId, canonicalAction);
                if (dt == null || dt.Rows.Count == 0)
                {
                    return new StoreActionResultDto
                    {
                        Success = false,
                        Message = "Booking could not be updated or is no longer open for changes."
                    };
                }

                DataRow r = dt.Rows[0];
                string msg;

                if (isProceed)
                {
                    string adjusted = FormatInrExact(ReadCol(r, "AdjustedAmountINR"));
                    string remaining = FormatInrExact(ReadCol(r, "RemainingConstructionINR"));
                    msg = $"Construction confirmed! Booking fee ({adjusted}) adjusted. Net balance: {remaining}.";

                    RepAudit.Log(
                        userId,
                        actorRole,
                        "BOOKING_PROCEEDED",
                        "Projects",
                        bookingId.ToString(),
                        $"Confirmed construction for booking #{bookingId} (adjusted {adjusted}).",
                        "Booked",
                        "ProceededToConstruction");
                }
                else
                {
                    string deduction = FormatInrExact(ReadCol(r, "DeductionAmountINR"));
                    string refund = FormatInrExact(ReadCol(r, "RefundAmountINR"));
                    msg = $"Booking cancelled. Deduction retained: {deduction}. Refund initiated: {refund}.";

                    RepAudit.Log(
                        userId,
                        actorRole,
                        "BOOKING_CANCELLED",
                        "Projects",
                        bookingId.ToString(),
                        $"Cancelled booking #{bookingId} (deducted {deduction}, refund {refund}).",
                        "Booked",
                        "CancelledRefunded");
                }

                return new StoreActionResultDto { Success = true, Message = msg };
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "UpdateBookingDecision", ex);
                return new StoreActionResultDto
                {
                    Success = false,
                    Message = "Could not update booking: " + ex.Message
                };
            }
        }

        public static void GetBookingStatusMeta(object statusObj, out string label, out string pillClass)
        {
            string status = Convert.ToString(statusObj);
            if (string.Equals(status, "Booked", StringComparison.OrdinalIgnoreCase))
            {
                label = "Booked";
                pillClass = "rk-pill-blue";
            }
            else if (string.Equals(status, "ProceededToConstruction", StringComparison.OrdinalIgnoreCase))
            {
                label = "In Construction";
                pillClass = "rk-pill-green";
            }
            else if (string.Equals(status, "CancelledRefunded", StringComparison.OrdinalIgnoreCase))
            {
                label = "Cancelled & Refunded";
                pillClass = "rk-pill-red";
            }
            else
            {
                label = string.IsNullOrWhiteSpace(status) ? "Unknown" : status;
                pillClass = "rk-pill-slate";
            }
        }

        public static string FormatInrExact(object val)
        {
            decimal amount = val == null || val == DBNull.Value ? 0m : Convert.ToDecimal(val);
            return RepCalculation.FormatInr(amount, decimals: false);
        }

        public static string FormatInrShort(object val)
        {
            decimal amount = val == null || val == DBNull.Value ? 0m : Convert.ToDecimal(val);
            if (amount >= 10000000m) return "₹" + (amount / 10000000m).ToString("0.##", InrCulture) + " Cr";
            if (amount >= 100000m) return "₹" + (amount / 100000m).ToString("0.##", InrCulture) + " L";
            return FormatInrExact(amount);
        }

        private static object ReadCol(DataRow r, string col)
        {
            return r.Table.Columns.Contains(col) ? r[col] : DBNull.Value;
        }
    }
}