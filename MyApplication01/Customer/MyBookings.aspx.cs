using System;
using System.Data;
using System.Globalization;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using MyApplication01.Classes;
using MyApplication01.Classes.Repository;

namespace MyApplication01.Customer
{
    public partial class MyBookings : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!RoleSecurity.RequireRoles(this, "Customer", "Agent", "Admin")) return;
            int userId = Convert.ToInt32(Session["LoginUserId"]);

            if (!IsPostBack)
            {
                BindBookings(userId);
            }
        }

        private void BindBookings(int userId)
        {
            DataTable dt = RepStore.GetUserBookings(userId);
            pnlEmpty.Visible = dt.Rows.Count == 0;
            rptBookings.DataSource = dt;
            rptBookings.DataBind();
        }

        protected void rptBookings_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName != "Proceed" && e.CommandName != "Cancel") return;
            if (!RoleSecurity.RequireRoles(this, "Customer", "Agent", "Admin")) return;

            int userId = Convert.ToInt32(Session["LoginUserId"]);
            string role = Convert.ToString(Session["LoginRole"]);

            int bookingId;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out bookingId) || bookingId <= 0)
            {
                ShowAlert("Invalid booking ID.", isError: true);
                return;
            }

            StoreActionResultDto result = RepStore.UpdateBookingDecision(bookingId, userId, role, e.CommandName);
            ShowAlert(result.Message, !result.Success);
            BindBookings(userId);
        }

        private void ShowAlert(string message, bool isError)
        {
            pnlAlert.Visible = true;
            pnlAlert.CssClass = isError ? "bk-alert err" : "bk-alert";
            lblAlert.Text = Server.HtmlEncode(message);
        }

        protected string RenderInvoiceLink(object invoiceIdObj)
        {
            int invId;
            if (invoiceIdObj == null || invoiceIdObj == DBNull.Value ||
                !int.TryParse(Convert.ToString(invoiceIdObj), out invId) || invId <= 0)
            {
                return string.Empty;
            }

            string url = HttpUtility.HtmlAttributeEncode(ResolveUrl("~/Invoice.aspx?id=" + invId));
            return "<a class=\"rk-portal-btn-outline\" href=\"" + url + "\">View GST Tax Invoice</a>";
        }

        protected string GetStatusLabel(object statusObj)
        {
            string label, pillClass;
            RepStore.GetBookingStatusMeta(statusObj, out label, out pillClass);
            return label;
        }

        protected string GetStatusPillClass(object statusObj)
        {
            string label, pillClass;
            RepStore.GetBookingStatusMeta(statusObj, out label, out pillClass);
            return pillClass;
        }

        protected string FormatPctForJs(object pctObj)
        {
            decimal pct = pctObj == null || pctObj == DBNull.Value ? 25m : Convert.ToDecimal(pctObj);
            return pct.ToString("0.##", CultureInfo.InvariantCulture);
        }

        protected string FormatInrExact(object val)
        {
            return RepStore.FormatInrExact(val);
        }

        protected string FormatInrShort(object val)
        {
            return RepStore.FormatInrShort(val);
        }
    }
}   