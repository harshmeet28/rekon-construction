using System;
using System.Collections.Generic;
using System.Data;
using System.Globalization;

namespace MyApplication01.Classes.Repository
{
    public class PortalDashboardDto
    {
        public string UserName { get; set; }
        public string Role { get; set; }

        // Bookings & Cart KPIs
        public int TotalBookings { get; set; }
        public int ActiveBookings { get; set; }
        public int ConfirmedProjects { get; set; }
        public int CancelledBookings { get; set; }
        public decimal TotalBookingFeesPaid { get; set; }
        public string TotalBookingFeesFormatted { get; set; }

        public int CartItemCount { get; set; }
        public decimal CartSubtotal { get; set; }
        public string CartSubtotalFormatted { get; set; }

        public List<PortalBookingDto> RecentBookings { get; set; } = new List<PortalBookingDto>();
        public List<FeaturedProjectDto> FeaturedProjects { get; set; } = new List<FeaturedProjectDto>();
    }

    public class PortalBookingDto
    {
        public int BookingId { get; set; }
        public int InvoiceId { get; set; }
        public string ProjectTitle { get; set; }
        public string CategoryName { get; set; }
        public string Status { get; set; }
        public string StatusLabel { get; set; }
        public string StatusClass { get; set; }
        public string BookingFeeFormatted { get; set; }
        public string EstimatedCostShort { get; set; }
        public string CreatedAt { get; set; }
    }

    public class FeaturedProjectDto
    {
        public int ProjectId { get; set; }
        public string Title { get; set; }
        public string CategoryName { get; set; }
        public string AreaSpec { get; set; }
        public int DurationMonths { get; set; }
        public string LocationScope { get; set; }
        public string ImageUrl { get; set; }
        public string BookingFeeFormatted { get; set; }
        public string EstimatedCostShort { get; set; }
    }

    public class RepPortal
    {
        private const string Filename = "RepPortal.cs";
        private static readonly CultureInfo InrCulture = new CultureInfo("en-IN");

        public static PortalDashboardDto GetPortalDashboard(
            int userId,
            string userName,
            string role,
            bool includeFeaturedProjects = true)
        {
            PortalDashboardDto dto = new PortalDashboardDto
            {
                UserName = string.IsNullOrWhiteSpace(userName) ? "REKON User" : userName.Trim(),
                Role = string.IsNullOrWhiteSpace(role) ? "Customer" : role.Trim(),
                TotalBookingFeesFormatted = FormatInrExact(0m),
                CartSubtotalFormatted = FormatInrExact(0m)
            };

            try
            {
                PortalData data = new PortalData();
                LoadBookingsSummary(data.GetUserBookings(userId), dto);
                LoadCartSummary(data.GetUserCart(userId), dto);

                if (includeFeaturedProjects)
                {
                    LoadFeaturedProjects(data.GetArchitectureProjects(), dto, 3);
                }
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetPortalDashboard", ex);
            }

            return dto;
        }

        private static void LoadBookingsSummary(DataTable dt, PortalDashboardDto dto)
        {
            if (dt == null || dt.Rows.Count == 0)
                return;

            bool hasId = dt.Columns.Contains("BookingId");
            bool hasInvoice = dt.Columns.Contains("InvoiceId");
            bool hasTitle = dt.Columns.Contains("ProjectTitle");
            bool hasCat = dt.Columns.Contains("CategoryName");
            bool hasStatus = dt.Columns.Contains("BookingStatus");
            bool hasFee = dt.Columns.Contains("BookingFeePaidINR");
            bool hasEst = dt.Columns.Contains("EstimatedCostSnapshotINR");
            bool hasDate = dt.Columns.Contains("CreatedAt");

            foreach (DataRow r in dt.Rows)
            {
                dto.TotalBookings++;

                string status = hasStatus && r["BookingStatus"] != DBNull.Value
                    ? Convert.ToString(r["BookingStatus"]).Trim()
                    : string.Empty;

                if (status.Equals("Booked", StringComparison.OrdinalIgnoreCase)) dto.ActiveBookings++;
                else if (status.Equals("ProceededToConstruction", StringComparison.OrdinalIgnoreCase)) dto.ConfirmedProjects++;
                else if (status.Equals("CancelledRefunded", StringComparison.OrdinalIgnoreCase)) dto.CancelledBookings++;

                decimal feePaid = hasFee && r["BookingFeePaidINR"] != DBNull.Value
                    ? Convert.ToDecimal(r["BookingFeePaidINR"])
                    : 0m;
                dto.TotalBookingFeesPaid += feePaid;

                if (dto.RecentBookings.Count < 5)
                {
                    decimal estCost = hasEst && r["EstimatedCostSnapshotINR"] != DBNull.Value
                        ? Convert.ToDecimal(r["EstimatedCostSnapshotINR"])
                        : 0m;

                    GetStatusMeta(status, out string statusLabel, out string statusClass);

                    dto.RecentBookings.Add(new PortalBookingDto
                    {
                        BookingId = hasId && r["BookingId"] != DBNull.Value ? Convert.ToInt32(r["BookingId"]) : 0,
                        InvoiceId = hasInvoice && r["InvoiceId"] != DBNull.Value ? Convert.ToInt32(r["InvoiceId"]) : 0,
                        ProjectTitle = hasTitle && r["ProjectTitle"] != DBNull.Value ? Convert.ToString(r["ProjectTitle"]) : "Untitled Project",
                        CategoryName = hasCat && r["CategoryName"] != DBNull.Value ? Convert.ToString(r["CategoryName"]) : string.Empty,
                        Status = status,
                        StatusLabel = statusLabel,
                        StatusClass = statusClass,
                        BookingFeeFormatted = FormatInrExact(feePaid),
                        EstimatedCostShort = FormatInrShort(estCost),
                        CreatedAt = hasDate && r["CreatedAt"] != DBNull.Value
                            ? Convert.ToDateTime(r["CreatedAt"]).ToString("dd MMM yyyy")
                            : "-"
                    });
                }
            }

            dto.TotalBookingFeesFormatted = FormatInrExact(dto.TotalBookingFeesPaid);
        }

        private static void LoadCartSummary(DataTable dt, PortalDashboardDto dto)
        {
            if (dt == null || dt.Rows.Count == 0)
                return;

            dto.CartItemCount = dt.Rows.Count;
            bool hasPrice = dt.Columns.Contains("UnitPriceINR");

            decimal subtotal = 0m;
            if (hasPrice)
            {
                foreach (DataRow r in dt.Rows)
                {
                    if (r["UnitPriceINR"] != DBNull.Value)
                        subtotal += Convert.ToDecimal(r["UnitPriceINR"]);
                }
            }

            dto.CartSubtotal = subtotal;
            dto.CartSubtotalFormatted = FormatInrExact(subtotal);
        }

        private static void LoadFeaturedProjects(DataTable dt, PortalDashboardDto dto, int maxItems)
        {
            if (dt == null || dt.Rows.Count == 0)
                return;

            bool hasId = dt.Columns.Contains("ProjectId");
            bool hasTitle = dt.Columns.Contains("Title");
            bool hasCat = dt.Columns.Contains("CategoryName");
            bool hasArea = dt.Columns.Contains("AreaSpec");
            bool hasMonths = dt.Columns.Contains("EstimatedDurationMonths");
            bool hasLoc = dt.Columns.Contains("LocationScope");
            bool hasImg = dt.Columns.Contains("ImageUrl");
            bool hasFee = dt.Columns.Contains("BookingFeeINR");
            bool hasEst = dt.Columns.Contains("EstimatedConstructionCostINR");

            foreach (DataRow r in dt.Rows)
            {
                if (dto.FeaturedProjects.Count >= maxItems)
                    break;

                decimal fee = hasFee && r["BookingFeeINR"] != DBNull.Value ? Convert.ToDecimal(r["BookingFeeINR"]) : 0m;
                decimal est = hasEst && r["EstimatedConstructionCostINR"] != DBNull.Value ? Convert.ToDecimal(r["EstimatedConstructionCostINR"]) : 0m;

                dto.FeaturedProjects.Add(new FeaturedProjectDto
                {
                    ProjectId = hasId && r["ProjectId"] != DBNull.Value ? Convert.ToInt32(r["ProjectId"]) : 0,
                    Title = hasTitle && r["Title"] != DBNull.Value ? Convert.ToString(r["Title"]) : "Untitled Blueprint",
                    CategoryName = hasCat && r["CategoryName"] != DBNull.Value ? Convert.ToString(r["CategoryName"]) : "Architecture",
                    AreaSpec = hasArea && r["AreaSpec"] != DBNull.Value ? Convert.ToString(r["AreaSpec"]) : string.Empty,
                    DurationMonths = hasMonths && r["EstimatedDurationMonths"] != DBNull.Value ? Convert.ToInt32(r["EstimatedDurationMonths"]) : 0,
                    LocationScope = hasLoc && r["LocationScope"] != DBNull.Value ? Convert.ToString(r["LocationScope"]) : string.Empty,
                    ImageUrl = hasImg && r["ImageUrl"] != DBNull.Value ? Convert.ToString(r["ImageUrl"]).Trim() : string.Empty,
                    BookingFeeFormatted = FormatInrExact(fee),
                    EstimatedCostShort = FormatInrShort(est)
                });
            }
        }

        private static void GetStatusMeta(string status, out string label, out string cssClass)
        {
            if (string.Equals(status, "Booked", StringComparison.OrdinalIgnoreCase))
            {
                label = "Booked";
                cssClass = "rk-pill-blue";
            }
            else if (string.Equals(status, "ProceededToConstruction", StringComparison.OrdinalIgnoreCase))
            {
                label = "In Construction";
                cssClass = "rk-pill-green";
            }
            else if (string.Equals(status, "CancelledRefunded", StringComparison.OrdinalIgnoreCase))
            {
                label = "Cancelled & Refunded";
                cssClass = "rk-pill-red";
            }
            else
            {
                label = string.IsNullOrWhiteSpace(status) ? "Unknown" : status;
                cssClass = "rk-pill-slate";
            }
        }

        private static string FormatInrExact(decimal amount)
        {
            return "₹" + amount.ToString("N0", InrCulture);
        }

        private static string FormatInrShort(decimal amount)
        {
            if (amount >= 10000000m) return "₹" + (amount / 10000000m).ToString("0.##", InrCulture) + " Cr";
            if (amount >= 100000m) return "₹" + (amount / 100000m).ToString("0.##", InrCulture) + " L";
            return FormatInrExact(amount);
        }
    }
}