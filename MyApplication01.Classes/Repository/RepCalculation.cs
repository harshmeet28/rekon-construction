using System;
using System.Globalization;
using System.Security.Cryptography;
using System.Text;

namespace MyApplication01.Classes.Repository
{
    public class GstBreakdownDto
    {
        public string SellerState { get; set; }
        public string BuyerState { get; set; }
        public bool IsIntraState { get; set; }
        public string SacCode { get; set; }
        public decimal GstRatePercent { get; set; }
        public decimal SubtotalINR { get; set; }
        public decimal DiscountINR { get; set; }
        public decimal TaxableAmountINR { get; set; }
        public decimal CgstINR { get; set; }
        public decimal SgstINR { get; set; }
        public decimal IgstINR { get; set; }
        public decimal TotalTaxINR { get; set; }
        public decimal GrandTotalINR { get; set; }
    }

    public class EmiScheduleDto
    {
        public decimal FinancedPrincipalINR { get; set; }
        public decimal DownPaymentINR { get; set; }
        public int TenureMonths { get; set; }
        public decimal AnnualRatePercent { get; set; }
        public decimal MonthlyEmiINR { get; set; }
        public decimal TotalPayableINR { get; set; }
        public decimal TotalInterestINR { get; set; }
    }

    public class CancellationRefundDto
    {
        public decimal BookingFeePaidINR { get; set; }
        public decimal DeductionPercent { get; set; }
        public decimal DeductionAmountINR { get; set; }
        public decimal RefundAmountINR { get; set; }
    }

    public class RepCalculation
    {
        public const string DefaultSellerState = "Punjab";
        public const string ArchitectureSacCode = "998321";
        public const decimal StandardGstRate = 18m;
        private static readonly CultureInfo InrCulture = new CultureInfo("en-IN");

        public static GstBreakdownDto CalculateGst(
            decimal subtotalINR,
            decimal discountINR,
            string buyerState,
            string sellerState = DefaultSellerState,
            decimal gstRatePercent = StandardGstRate,
            string sacCode = ArchitectureSacCode)
        {
            string cleanSeller = string.IsNullOrWhiteSpace(sellerState) ? DefaultSellerState : sellerState.Trim();
            string cleanBuyer = string.IsNullOrWhiteSpace(buyerState) ? cleanSeller : buyerState.Trim();
            bool isIntra = string.Equals(cleanSeller, cleanBuyer, StringComparison.OrdinalIgnoreCase);

            decimal safeSubtotal = Math.Max(0m, Math.Round(subtotalINR, 2, MidpointRounding.AwayFromZero));
            decimal safeDiscount = Math.Min(safeSubtotal, Math.Max(0m, Math.Round(discountINR, 2, MidpointRounding.AwayFromZero)));
            decimal taxable = safeSubtotal - safeDiscount;
            decimal totalTax = Math.Round(taxable * gstRatePercent / 100m, 2, MidpointRounding.AwayFromZero);

            decimal cgst = 0m;
            decimal sgst = 0m;
            decimal igst = 0m;

            if (isIntra)
            {
                cgst = Math.Round(totalTax / 2m, 2, MidpointRounding.AwayFromZero);
                sgst = totalTax - cgst;
            }
            else
            {
                igst = totalTax;
            }

            return new GstBreakdownDto
            {
                SellerState = cleanSeller,
                BuyerState = cleanBuyer,
                IsIntraState = isIntra,
                SacCode = sacCode,
                GstRatePercent = gstRatePercent,
                SubtotalINR = safeSubtotal,
                DiscountINR = safeDiscount,
                TaxableAmountINR = taxable,
                CgstINR = cgst,
                SgstINR = sgst,
                IgstINR = igst,
                TotalTaxINR = totalTax,
                GrandTotalINR = taxable + totalTax
            };
        }

        public static EmiScheduleDto CalculateEmi(
            decimal estimatedCostINR,
            decimal bookingFeeINR,
            decimal downPaymentPct,
            int tenureYears,
            decimal annualRatePct = 8.75m)
        {
            decimal netCost = Math.Max(0m, estimatedCostINR - bookingFeeINR);
            decimal clampedDownPct = Math.Max(0m, Math.Min(90m, downPaymentPct));
            decimal downAmount = Math.Round(netCost * clampedDownPct / 100m, 2, MidpointRounding.AwayFromZero);
            decimal principal = Math.Max(0m, netCost - downAmount);
            int months = Math.Max(1, tenureYears * 12);

            decimal monthlyEmi;
            if (annualRatePct <= 0m)
            {
                monthlyEmi = Math.Round(principal / months, 0, MidpointRounding.AwayFromZero);
            }
            else
            {
                double r = (double)(annualRatePct / 12m / 100m);
                double factor = Math.Pow(1d + r, months);
                double emi = ((double)principal * r * factor) / (factor - 1d);
                monthlyEmi = Math.Round((decimal)emi, 0, MidpointRounding.AwayFromZero);
            }

            decimal totalPayable = monthlyEmi * months;
            return new EmiScheduleDto
            {
                FinancedPrincipalINR = principal,
                DownPaymentINR = downAmount,
                TenureMonths = months,
                AnnualRatePercent = annualRatePct,
                MonthlyEmiINR = monthlyEmi,
                TotalPayableINR = totalPayable,
                TotalInterestINR = Math.Max(0m, totalPayable - principal)
            };
        }

        public static CancellationRefundDto CalculateCancellationRefund(decimal bookingFeePaidINR, decimal deductionPct)
        {
            decimal safeFee = Math.Max(0m, bookingFeePaidINR);
            decimal safePct = Math.Max(0m, Math.Min(100m, deductionPct));
            decimal deduction = Math.Round(safeFee * safePct / 100m, 2, MidpointRounding.AwayFromZero);

            return new CancellationRefundDto
            {
                BookingFeePaidINR = safeFee,
                DeductionPercent = safePct,
                DeductionAmountINR = deduction,
                RefundAmountINR = Math.Max(0m, safeFee - deduction)
            };
        }

        /// <summary>
        /// Verifies Razorpay X-Razorpay-Signature (HMAC-SHA256 lowercase hex over raw request bytes)
        /// using a constant-time comparison compatible with .NET Framework 4.x.
        /// </summary>
        public static bool VerifyRazorpaySignature(byte[] rawBody, string signatureHeader, string webhookSecret)
        {
            if (rawBody == null || string.IsNullOrWhiteSpace(signatureHeader) || string.IsNullOrWhiteSpace(webhookSecret))
                return false;

            byte[] keyBytes = Encoding.UTF8.GetBytes(webhookSecret);
            string expectedHex;
            using (HMACSHA256 hmac = new HMACSHA256(keyBytes))
            {
                byte[] hash = hmac.ComputeHash(rawBody);
                expectedHex = BitConverter.ToString(hash).Replace("-", string.Empty).ToLowerInvariant();
            }

            byte[] expectedBytes = Encoding.UTF8.GetBytes(expectedHex);
            byte[] providedBytes = Encoding.UTF8.GetBytes(signatureHeader.Trim().ToLowerInvariant());
            return FixedTimeEquals(expectedBytes, providedBytes);
        }

        public static string ComputeSha256Hex(byte[] data)
        {
            using (SHA256 sha = SHA256.Create())
            {
                byte[] hash = sha.ComputeHash(data ?? new byte[0]);
                return BitConverter.ToString(hash).Replace("-", string.Empty).ToLowerInvariant();
            }
        }

        public static string FormatInr(decimal amount, bool decimals = true)
        {
            return "₹" + amount.ToString(decimals ? "N2" : "N0", InrCulture);
        }

        private static bool FixedTimeEquals(byte[] left, byte[] right)
        {
            if (left == null || right == null || left.Length != right.Length)
                return false;

            int diff = 0;
            for (int i = 0; i < left.Length; i++)
            {
                diff |= left[i] ^ right[i];
            }
            return diff == 0;
        }
    }
}