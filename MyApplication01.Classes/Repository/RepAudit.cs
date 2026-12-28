using System;
using System.Collections.Generic;
using System.Data;

namespace MyApplication01.Classes.Repository
{
    public class AuditStatsDto
    {
        public int TotalEvents { get; set; }
        public int TodayEvents { get; set; }
        public int RoleChanges { get; set; }
        public int RejectedWebhooks { get; set; }
    }

    public class AuditRowDto
    {
        public long AuditId { get; set; }
        public string UserDisplay { get; set; }
        public string ActionType { get; set; }
        public string Module { get; set; }
        public string EntityId { get; set; }
        public string Description { get; set; }
        public string DiffText { get; set; }
        public string IpAddress { get; set; }
        public string CreatedAt { get; set; }
    }

    public class WebhookRowDto
    {
        public long WebhookLogId { get; set; }
        public string Provider { get; set; }
        public string EventId { get; set; }
        public string EventType { get; set; }
        public string OrderId { get; set; }
        public string PaymentId { get; set; }
        public string AmountFormatted { get; set; }
        public bool SignatureValid { get; set; }
        public string ProcessStatus { get; set; }
        public string ReceivedAt { get; set; }
    }

    public class AuditDashboardResultDto
    {
        public bool Success { get; set; }
        public string Message { get; set; }
        public AuditStatsDto Stats { get; set; } = new AuditStatsDto();
        public int TotalRecords { get; set; }
        public int CurrentPage { get; set; }
        public int TotalPages { get; set; }
        public List<AuditRowDto> Logs { get; set; } = new List<AuditRowDto>();
        public List<WebhookRowDto> Webhooks { get; set; } = new List<WebhookRowDto>();
    }

    public class RepAudit
    {
        private const string Filename = "RepAudit.cs";

        /// <summary>
        /// Fire-and-log helper safe to call from any Repository without interrupting the main business flow.
        /// </summary>
        public static void Log(
            int? actorUserId,
            string actorRole,
            string actionType,
            string module,
            string entityId,
            string description,
            string oldValue = null,
            string newValue = null)
        {
            try
            {
                AuditLog entry = new AuditLog
                {
                    UserId = actorUserId,
                    UserRole = actorRole,
                    ActionType = string.IsNullOrWhiteSpace(actionType) ? "EVENT" : actionType,
                    Module = string.IsNullOrWhiteSpace(module) ? "System" : module,
                    EntityId = entityId,
                    Description = string.IsNullOrWhiteSpace(description) ? "Action recorded." : description,
                    OldValue = oldValue,
                    NewValue = newValue
                };
                entry.Add();
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "Log", ex);
            }
        }

        public static AuditDashboardResultDto GetAuditData(string module, string search, int page, int pageSize = 15)
        {
            AuditDashboardResultDto result = new AuditDashboardResultDto { Success = true };
            string safeModule = string.IsNullOrWhiteSpace(module) ? "All" : module.Trim();
            int safePage = page < 1 ? 1 : page;
            int safeSize = pageSize < 1 ? 15 : pageSize;

            try
            {
                DataTable dtStats = AuditLog.GetStats();
                if (dtStats != null && dtStats.Rows.Count > 0)
                {
                    DataRow s = dtStats.Rows[0];
                    result.Stats.TotalEvents = ToInt(s["TotalEvents"]);
                    result.Stats.TodayEvents = ToInt(s["TodayEvents"]);
                    result.Stats.RoleChanges = ToInt(s["RoleChanges"]);
                    result.Stats.RejectedWebhooks = ToInt(s["RejectedWebhooks"]);
                }

                result.TotalRecords = AuditLog.GetCount(safeModule, search);
                result.TotalPages = Math.Max(1, (int)Math.Ceiling(result.TotalRecords / (double)safeSize));
                if (safePage > result.TotalPages) safePage = result.TotalPages;
                result.CurrentPage = safePage;

                DataTable dtLogs = AuditLog.GetList(safeModule, search, safePage, safeSize);
                if (dtLogs != null && dtLogs.Rows.Count > 0)
                {
                    foreach (DataRow r in dtLogs.Rows)
                    {
                        string uid = r["UserId"] == DBNull.Value ? "System" : "User #" + Convert.ToString(r["UserId"]);
                        string role = r["UserRole"] == DBNull.Value ? string.Empty : Convert.ToString(r["UserRole"]);
                        string oldVal = r["OldValue"] == DBNull.Value ? string.Empty : Convert.ToString(r["OldValue"]);
                        string newVal = r["NewValue"] == DBNull.Value ? string.Empty : Convert.ToString(r["NewValue"]);

                        result.Logs.Add(new AuditRowDto
                        {
                            AuditId = Convert.ToInt64(r["AuditId"]),
                            UserDisplay = string.IsNullOrWhiteSpace(role) ? uid : uid + " (" + role + ")",
                            ActionType = Convert.ToString(r["ActionType"]) ?? string.Empty,
                            Module = Convert.ToString(r["Module"]) ?? string.Empty,
                            EntityId = r["EntityId"] == DBNull.Value ? "-" : Convert.ToString(r["EntityId"]),
                            Description = Convert.ToString(r["Description"]) ?? string.Empty,
                            DiffText = (!string.IsNullOrEmpty(oldVal) || !string.IsNullOrEmpty(newVal))
                                ? (string.IsNullOrEmpty(oldVal) ? "—" : oldVal) + " \u2192 " + (string.IsNullOrEmpty(newVal) ? "—" : newVal)
                                : "-",
                            IpAddress = r["IpAddress"] == DBNull.Value ? "-" : Convert.ToString(r["IpAddress"]),
                            CreatedAt = r["CreatedAt"] == DBNull.Value
                                ? "-"
                                : Convert.ToDateTime(r["CreatedAt"]).ToString("dd MMM yyyy HH:mm")
                        });
                    }
                }

                DataTable dtHooks = AuditLog.GetRecentWebhooks();
                if (dtHooks != null && dtHooks.Rows.Count > 0)
                {
                    foreach (DataRow w in dtHooks.Rows)
                    {
                        decimal amt = w["AmountINR"] == DBNull.Value ? 0m : Convert.ToDecimal(w["AmountINR"]);
                        result.Webhooks.Add(new WebhookRowDto
                        {
                            WebhookLogId = Convert.ToInt64(w["WebhookLogId"]),
                            Provider = Convert.ToString(w["Provider"]) ?? string.Empty,
                            EventId = Convert.ToString(w["EventId"]) ?? string.Empty,
                            EventType = Convert.ToString(w["EventType"]) ?? string.Empty,
                            OrderId = w["RazorpayOrderId"] == DBNull.Value ? "-" : Convert.ToString(w["RazorpayOrderId"]),
                            PaymentId = w["RazorpayPaymentId"] == DBNull.Value ? "-" : Convert.ToString(w["RazorpayPaymentId"]),
                            AmountFormatted = amt > 0m ? RepCalculation.FormatInr(amt, decimals: true) : "-",
                            SignatureValid = w["SignatureValid"] != DBNull.Value && Convert.ToBoolean(w["SignatureValid"]),
                            ProcessStatus = Convert.ToString(w["ProcessStatus"]) ?? string.Empty,
                            ReceivedAt = w["ReceivedAt"] == DBNull.Value
                                ? "-"
                                : Convert.ToDateTime(w["ReceivedAt"]).ToString("dd MMM yyyy HH:mm")
                        });
                    }
                }
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetAuditData", ex);
                result.Success = false;
                result.Message = "Unable to load audit logs. Check dbo.Errors for details.";
            }

            return result;
        }

        private static int ToInt(object val)
        {
            return val == DBNull.Value ? 0 : Convert.ToInt32(val);
        }
    }
}