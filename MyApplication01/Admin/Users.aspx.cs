using System;
using System.Collections.Generic;
using System.Data;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using MyApplication01.Classes;
using MyApplication01.Classes.Repository;

namespace MyApplication01
{
    public partial class AdminUsers : Page
    {
        private const int PageSize = 10;

        protected int CurrentPage
        {
            get { return ViewState["CurrentPage"] == null ? 1 : Convert.ToInt32(ViewState["CurrentPage"]); }
            set { ViewState["CurrentPage"] = value; }
        }

        private int CurrentUserId
        {
            get { return Session["LoginUserId"] == null ? 0 : Convert.ToInt32(Session["LoginUserId"]); }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!RoleSecurity.RequireRole(this, "Admin")) return;
            if (!IsPostBack) BindUsers();
        }

        private static void SetSelectedRole(DropDownList ddl, string role)
        {
            ddl.ClearSelection();
            string cleanRole = (role ?? "").Trim();
            ListItem match = null;

            foreach (ListItem item in ddl.Items)
            {
                if (string.Equals(item.Value, cleanRole, StringComparison.OrdinalIgnoreCase))
                {
                    match = item;
                    break;
                }
            }

            if (match != null)
            {
                match.Selected = true;
            }
            else if (!string.IsNullOrWhiteSpace(cleanRole))
            {
                ddl.Items.Add(new ListItem(cleanRole, cleanRole));
                ddl.SelectedValue = cleanRole;
            }
        }

        private void BindUsers(bool clearMessage = true)
        {
            DataTable dt = RepUsers.GetAllUsers();

            int totalRecords = dt.Rows.Count;
            int totalPages = Math.Max(1, (int)Math.Ceiling((double)totalRecords / PageSize));
            if (CurrentPage > totalPages) CurrentPage = totalPages;
            if (CurrentPage < 1) CurrentPage = 1;

            int startIndex = (CurrentPage - 1) * PageSize;
            DataTable pageTable = dt.Clone();
            for (int i = startIndex; i < startIndex + PageSize && i < totalRecords; i++)
            {
                pageTable.ImportRow(dt.Rows[i]);
            }

            rptUsers.DataSource = pageTable;
            rptUsers.DataBind();

            List<int> pages = new List<int>();
            for (int i = 1; i <= totalPages; i++) pages.Add(i);
            rptPager.DataSource = pages;
            rptPager.DataBind();

            if (clearMessage) lblMessage.Text = "";

            string countText = totalRecords == 0
                ? "Showing 0 users"
                : "Showing " + pageTable.Rows.Count + " of " + totalRecords + " users";

            ClientScript.RegisterStartupScript(
                this.GetType(),
                "userCount",
                "var uc=document.getElementById('userCount'); if(uc) uc.textContent='" +
                HttpUtility.JavaScriptStringEncode(countText) + "';",
                true);
        }

        protected void rptUsers_ItemDataBound(object sender, RepeaterItemEventArgs e)
        {
            if (e.Item.ItemType != ListItemType.Item && e.Item.ItemType != ListItemType.AlternatingItem)
                return;

            DataRowView row = e.Item.DataItem as DataRowView;
            if (row == null) return;

            DropDownList ddlRowRole = e.Item.FindControl("ddlRowRole") as DropDownList;
            LinkButton btnUpdateRole = e.Item.FindControl("btnUpdateRole") as LinkButton;
            LinkButton btnDeactivate = e.Item.FindControl("btnDeactivate") as LinkButton;
            Label lblSelfTag = e.Item.FindControl("lblSelfTag") as Label;

            int rowUserId = Convert.ToInt32(row["UserId"]);
            string rowRole = Convert.ToString(row["Role"]);

            if (ddlRowRole != null)
            {
                SetSelectedRole(ddlRowRole, rowRole);
                ddlRowRole.CssClass = "inline-role-select role-" + rowRole.Trim().ToLowerInvariant();

                if (rowUserId == CurrentUserId)
                {
                    ddlRowRole.Enabled = false;
                    ddlRowRole.ToolTip = "You cannot change your own role";
                }
            }

            if (rowUserId == CurrentUserId)
            {
                if (btnUpdateRole != null) btnUpdateRole.Visible = false;
                if (btnDeactivate != null) btnDeactivate.Visible = false;
                if (lblSelfTag != null) lblSelfTag.Visible = true;
            }
        }

        protected void rptPager_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "ChangePage")
            {
                CurrentPage = Convert.ToInt32(e.CommandArgument);
                BindUsers();
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!RoleSecurity.RequireRole(this, "Admin")) return;

            int parsedId;
            int? userId = int.TryParse(hfUserId.Value, out parsedId) ? parsedId : (int?)null;

            AuthResult result = RepUsers.SaveManagedUser(
                userId,
                txtFullName.Text,
                txtPhone.Text,
                txtEmail.Text,
                ddlRole.SelectedValue,
                ddlActive.SelectedValue == "1",
                txtInitialPassword.Text,
                CurrentUserId);

            if (result.Status == "success")
            {
                ClearForm();
                BindUsers(false);
                Message(result.Message, false);
            }
            else
            {
                Message(result.Message, true);
            }
        }

        protected void rptUsers_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (!RoleSecurity.RequireRole(this, "Admin")) return;

            int userId = Convert.ToInt32(e.CommandArgument);

            if (e.CommandName == "EditUser")
            {
                LoadUser(userId);
            }
            else if (e.CommandName == "UpdateRole")
            {
                DropDownList ddlRowRole = e.Item.FindControl("ddlRowRole") as DropDownList;
                if (ddlRowRole != null)
                {
                    AuthResult result = RepUsers.UpdateUserRole(userId, ddlRowRole.SelectedValue, CurrentUserId);
                    if (result.Status == "success") BindUsers(false);
                    Message(result.Message, result.Status != "success", true);
                }
            }
            else if (e.CommandName == "DeactivateUser")
            {
                AuthResult result = RepUsers.DeactivateUser(userId, CurrentUserId);
                if (result.Status == "success") BindUsers(false);
                Message(result.Message, result.Status != "success", true);
            }
        }

        private void LoadUser(int userId)
        {
            UserAccount user = RepUsers.GetUserById(userId);
            if (user == null)
            {
                Message("User was not found.", true, true);
                return;
            }

            hfUserId.Value = user.UserId.ToString();
            txtFullName.Text = user.FullName;
            txtPhone.Text = user.PhoneNumber;
            txtEmail.Text = user.Email;
            SetSelectedRole(ddlRole, user.Role);
            ddlActive.SelectedValue = user.IsActive ? "1" : "0";
            btnSave.Text = "Update User";

            ClientScript.RegisterStartupScript(
                this.GetType(),
                "scrollEdit",
                "var t=document.getElementById('formTitle'); if(t) t.textContent='Edit User #" + user.UserId + "'; scrollToUserForm();",
                true);
        }

        protected void btnClear_Click(object sender, EventArgs e)
        {
            ClearForm();
            lblMessage.Text = "";
        }

        private void ClearForm()
        {
            hfUserId.Value = "";
            txtFullName.Text = txtPhone.Text = txtEmail.Text = txtInitialPassword.Text = "";
            ddlRole.SelectedValue = "Customer";
            ddlActive.SelectedValue = "1";
            btnSave.Text = "Save User";

            ClientScript.RegisterStartupScript(
                this.GetType(),
                "rkResetFormTitle",
                "var t=document.getElementById('formTitle'); if(t) t.textContent='Create / Edit User';",
                true);
        }

        private void Message(string value, bool error, bool showPopup = false)
        {
            lblMessage.Text = Server.HtmlEncode(value);
            lblMessage.ForeColor = error ? System.Drawing.Color.Firebrick : System.Drawing.Color.SeaGreen;

            if (showPopup)
            {
                string safeJs = HttpUtility.JavaScriptStringEncode(value);
                ClientScript.RegisterStartupScript(
                    this.GetType(),
                    "rkRoleAlert",
                    "if(typeof AlertConfirmWithoutReload==='function'){AlertConfirmWithoutReload('" + safeJs + "');}",
                    true);
            }
        }
    }
}