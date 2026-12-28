using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
using MyApplication01.Classes;
using MyApplication01.Classes.Repository;

namespace MyApplication01.Agent
{
    public partial class MyLeads : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!RoleSecurity.RequireRoles(this, "Agent", "Admin")) return;
            int userId = Convert.ToInt32(Session["LoginUserId"]);

            if (!IsPostBack)
            {
                BindClaimedLeads(userId);
            }
        }

        private void BindClaimedLeads(int agentUserId)
        {
            DataTable dt = RepLead.GetClaimedLeads(agentUserId);
            pnlEmpty.Visible = dt.Rows.Count == 0;
            rptClaimedLeads.DataSource = dt;
            rptClaimedLeads.DataBind();
        }

        protected void rptClaimedLeads_ItemDataBound(object sender, RepeaterItemEventArgs e)
        {
            if (e.Item.ItemType != ListItemType.Item && e.Item.ItemType != ListItemType.AlternatingItem)
                return;

            DataRowView row = e.Item.DataItem as DataRowView;
            DropDownList ddlStatus = e.Item.FindControl("ddlLeadStatus") as DropDownList;
            if (row == null || ddlStatus == null)
                return;

            string currentStatus = (Convert.ToString(row["LeadStatus"]) ?? string.Empty).Trim();
            ddlStatus.ClearSelection();

            ListItem match = null;
            foreach (ListItem item in ddlStatus.Items)
            {
                if (string.Equals(item.Value, currentStatus, StringComparison.OrdinalIgnoreCase))
                {
                    match = item;
                    break;
                }
            }

            if (match != null)
            {
                match.Selected = true;
            }
            else if (!string.IsNullOrWhiteSpace(currentStatus))
            {
                ddlStatus.Items.Add(new ListItem(currentStatus, currentStatus));
                ddlStatus.SelectedValue = currentStatus;
            }
        }

        protected void rptClaimedLeads_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName != "UpdateLead") return;
            if (!RoleSecurity.RequireRoles(this, "Agent", "Admin")) return;

            int agentUserId = Convert.ToInt32(Session["LoginUserId"]);
            string role = Convert.ToString(Session["LoginRole"]);

            int leadId;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out leadId) || leadId <= 0)
            {
                ShowAlert("Invalid lead ID.", isError: true);
                return;
            }

            DropDownList ddlStatus = e.Item.FindControl("ddlLeadStatus") as DropDownList;
            TextBox txtNotes = e.Item.FindControl("txtNotes") as TextBox;
            if (ddlStatus == null || txtNotes == null)
            {
                ShowAlert("Could not read lead update fields.", isError: true);
                return;
            }

            LeadActionResultDto result = RepLead.UpdateLeadStatus(
                agentUserId,
                role,
                leadId,
                ddlStatus.SelectedValue,
                txtNotes.Text);

            ShowAlert(result.Message, !result.Success);
            BindClaimedLeads(agentUserId);
        }

        private void ShowAlert(string message, bool isError)
        {
            pnlAlert.Visible = true;
            pnlAlert.CssClass = isError ? "ml-alert err" : "ml-alert";
            lblAlert.Text = Server.HtmlEncode(message);
        }

        protected string GetStatusPillClass(object statusObj)
        {
            return RepLead.GetStatusPillClass(Convert.ToString(statusObj));
        }

        protected string FormatInrShort(object val)
        {
            return RepLead.FormatInrShort(val);
        }
    }
}