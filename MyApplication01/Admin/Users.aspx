<%@ Page Title="Database - User Management"
    Language="C#"
    MasterPageFile="~/Dashboard.Master"
    AutoEventWireup="true"
    CodeBehind="Users.aspx.cs"
    Inherits="MyApplication01.AdminUsers" %>

<asp:Content ID="UsersContent"
    ContentPlaceHolderID="MainContent"
    runat="server">

<style>
.um-head { display: flex; justify-content: space-between; align-items: center; margin-bottom: 22px; flex-wrap: wrap; }
.um-head h1 { margin: 0; color: #064e49; font-size: 27px; }
.um-head p { color: #81918a; margin: 6px 0 0; font-size: 13px; }
.um-panel { background: #fff; border: 1px solid #e5ece8; border-radius: 12px; margin-bottom: 22px; box-shadow: 0 3px 12px rgba(0,0,0,0.035); }

.form-panel { padding: 23px; }
.form-panel h2 { margin: 0 0 20px; color: #174d43; font-size: 20px; }
.um-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 16px; }
.um-field label { display: block; font-size: 12px; font-weight: 700; color: #49645d; margin-bottom: 7px; }
.um-input { width: 100%; height: 42px; padding: 8px 11px; border: 1px solid #d5e0da; border-radius: 7px; background: #fff; color: #34483f; box-sizing: border-box; outline: none; }
.um-input:focus { border-color: #087f68; box-shadow: 0 0 0 3px rgba(8,127,104,0.08); }
.um-btn { border: none; border-radius: 7px; padding: 11px 17px; background: #087f68; color: #fff; font-weight: 600; cursor: pointer; margin: 18px 7px 0 0; }
.um-btn:hover { background: #066653; }
.um-btn.secondary { background: #e4f4ed; color: #075b55; }
.um-message { display: block; margin-top: 14px; font-weight: 600; font-size: 13px; }

.directory-panel { overflow: hidden; }
.directory-header { display: flex; justify-content: space-between; align-items: center; padding: 22px; gap: 18px; flex-wrap: wrap; border-bottom: 1px solid #e8eeeb; }
.directory-title h2 { margin: 0; color: #164b41; font-size: 21px; }
.directory-title p { margin: 6px 0 0; color: #87958f; font-size: 12px; }
.directory-tools { display: flex; align-items: center; gap: 9px; flex-wrap: wrap; }
.directory-search, .directory-filter { height: 39px; padding: 0 12px; border: 1px solid #dce5e1; border-radius: 7px; outline: none; background: #fff; color: #34483f; font-size: 12px; }
.directory-search { width: 190px; }
.directory-filter { width: 125px; }
.directory-search:focus, .directory-filter:focus { border-color: #087f68; }
.new-user-btn { background: #087fda; color: #fff; border: none; padding: 11px 15px; border-radius: 7px; cursor: pointer; font-weight: 600; font-size: 12px; }
.new-user-btn:hover { background: #0669b5; }

.um-table-wrap { width: 100%; overflow-x: auto; }
.directory-table { width: 100%; min-width: 960px; border-collapse: collapse; }
.directory-table th { background: #f7faf8; color: #65776f; font-size: 12px; font-weight: 700; text-align: left; padding: 15px 16px; border-bottom: 1px solid #e5ece8; white-space: nowrap; }
.directory-table td { padding: 13px 16px; font-size: 12px; color: #44554e; border-bottom: 1px solid #edf1ef; vertical-align: middle; }
.directory-table tbody tr { transition: background 0.2s ease; }
.directory-table tbody tr:hover { background: #f8fbf9; }

.directory-user { display: flex; align-items: center; gap: 11px; min-width: 170px; }
.directory-user strong { display: block; color: #263b32; font-size: 12px; }
.directory-user small { display: block; margin-top: 4px; color: #98a69f; font-size: 10px; }
.user-avatar { width: 36px; height: 36px; flex-shrink: 0; display: flex; justify-content: center; align-items: center; border-radius: 50%; background: #e0f3eb; color: #087f68; font-weight: bold; font-size: 14px; }

/* Inline Role Dropdown */
.inline-role-wrap { display: flex; align-items: center; gap: 6px; }
.inline-role-select {
    height: 32px;
    padding: 0 8px;
    border: 1px solid #d5e0da;
    border-radius: 6px;
    font-size: 11px;
    font-weight: 700;
    outline: none;
    cursor: pointer;
    background: #fff;
    color: #34483f;
}
.inline-role-select.role-admin { background: #ffe5eb; color: #b81f4d; border-color: #f8bccb; }
.inline-role-select.role-employee { background: #e1ecff; color: #1769d2; border-color: #bfd6ff; }
.inline-role-select.role-agent { background: #fef3c7; color: #92400e; border-color: #fde68a; }
.inline-role-select.role-customer { background: #e4f4ed; color: #087f68; border-color: #b7e4d3; }
.inline-role-select:disabled { opacity: 0.7; cursor: not-allowed; }
.inline-role-btn {
    height: 32px;
    padding: 0 11px;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    border-radius: 6px;
    background: #075b55;
    color: #fff;
    text-decoration: none;
    font-size: 11px;
    font-weight: 700;
    white-space: nowrap;
}
.inline-role-btn:hover { background: #0b655b; color: #fff; }
.self-role-tag { font-size: 10px; color: #718780; font-style: italic; white-space: nowrap; }

.status-badge { display: inline-block; padding: 5px 10px; border-radius: 20px; font-size: 10px; font-weight: 700; white-space: nowrap; }
.status-badge.active { background: #d9f5e8; color: #138653; }
.status-badge.inactive { background: #ffe1e1; color: #c63737; }

.table-actions { display: flex; gap: 7px; }
.action-btn { width: 32px; height: 32px; display: inline-flex; align-items: center; justify-content: center; border-radius: 6px; border: 1px solid #dce5e1; text-decoration: none; font-size: 15px; cursor: pointer; }
.edit-btn { color: #4775b8; background: #f5f8ff; }
.delete-btn { color: #d34c4c; background: #fff5f5; }
.action-btn:hover { opacity: 0.7; }

.directory-footer { display: flex; justify-content: space-between; align-items: center; padding: 16px 20px; color: #87968f; font-size: 11px; gap: 10px; }
.no-users { padding: 25px; text-align: center; color: #84938e; font-size: 13px; }
.pagination { display: flex; justify-content: flex-end; align-items: center; gap: 6px; }
.pager-link { display: inline-flex; justify-content: center; align-items: center; min-width: 32px; height: 32px; padding: 0 9px; border: 1px solid #dce5e1; border-radius: 6px; background: #fff; color: #087f68; text-decoration: none; font-size: 12px; font-weight: 600; }
.pager-link:hover { background: #e4f4ed; }
.pager-link.active { background: #087f68; border-color: #087f68; color: #fff; }

@media(max-width: 700px) {
    .um-grid { grid-template-columns: 1fr; }
    .directory-header { align-items: flex-start; }
    .directory-tools { width: 100%; }
    .directory-search { flex: 1; min-width: 130px; }
    .directory-filter { flex: 1; }
    .directory-footer { flex-direction: column; align-items: flex-start; }
    .pagination { width: 100%; justify-content: flex-end; flex-wrap: wrap; }
}
</style>

<div class="um-head">
    <div>
        <h1>User Database</h1>
        <p>Manage user accounts and change Admin, Employee, Agent, or Customer roles directly in the list.</p>
    </div>
</div>

<!-- CREATE / EDIT USER FORM -->
<div class="um-panel form-panel" id="userForm">
    <h2 id="formTitle">Create / Edit User</h2>

    <asp:HiddenField ID="hfUserId" runat="server" />

    <div class="um-grid">
        <div class="um-field">
            <label>Full name</label>
            <asp:TextBox ID="txtFullName" runat="server" CssClass="um-input" MaxLength="150" />
        </div>

        <div class="um-field">
            <label>Phone number</label>
            <asp:TextBox ID="txtPhone" runat="server" CssClass="um-input" MaxLength="20" />
        </div>

        <div class="um-field">
            <label>Email</label>
            <asp:TextBox ID="txtEmail" runat="server" CssClass="um-input" TextMode="Email" MaxLength="150" />
        </div>

        <div class="um-field">
            <label>Role</label>
            <asp:DropDownList ID="ddlRole" runat="server" CssClass="um-input">
                <asp:ListItem Value="Customer">Customer</asp:ListItem>
                <asp:ListItem Value="Employee">Employee</asp:ListItem>
                <asp:ListItem Value="Agent">Agent</asp:ListItem>
                <asp:ListItem Value="Admin">Admin</asp:ListItem>
            </asp:DropDownList>
        </div>

        <div class="um-field">
            <label>Initial password (required for new users only)</label>
            <asp:TextBox ID="txtInitialPassword" runat="server" CssClass="um-input" TextMode="Password" />
        </div>

        <div class="um-field">
            <label>Account status</label>
            <asp:DropDownList ID="ddlActive" runat="server" CssClass="um-input">
                <asp:ListItem Value="1">Active</asp:ListItem>
                <asp:ListItem Value="0">Inactive</asp:ListItem>
            </asp:DropDownList>
        </div>
    </div>

    <asp:Button ID="btnSave" runat="server" Text="Save User" CssClass="um-btn" OnClick="btnSave_Click" />
    <asp:Button ID="btnClear" runat="server" Text="Clear Form" CssClass="um-btn secondary" CausesValidation="false" OnClick="btnClear_Click" />
    <asp:Label ID="lblMessage" runat="server" CssClass="um-message" />
</div>

<!-- USER DIRECTORY -->
<div class="um-panel directory-panel">
    <div class="directory-header">
        <div class="directory-title">
            <h2>User Directory</h2>
            <p>View accounts and switch roles inline using the dropdown and Save button.</p>
        </div>

        <div class="directory-tools">
            <input type="text" id="searchUsers" class="directory-search" placeholder="Search users..." onkeyup="filterUsers()" />

            <select id="filterRole" class="directory-filter" onchange="filterUsers()">
                <option value="">All roles</option>
                <option value="Admin">Admin</option>
                <option value="Employee">Employee</option>
                <option value="Agent">Agent</option>
                <option value="Customer">Customer</option>
            </select>

            <button type="button" class="new-user-btn" onclick="scrollToUserForm()">+ New User</button>
        </div>
    </div>

    <div class="um-table-wrap">
        <table class="directory-table">
            <thead>
                <tr>
                    <th>User</th>
                    <th>Email</th>
                    <th>Phone</th>
                    <th>Role (Change Inline)</th>
                    <th>Status</th>
                    <th>Created</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                <asp:Repeater
                    ID="rptUsers"
                    runat="server"
                    OnItemCommand="rptUsers_ItemCommand"
                    OnItemDataBound="rptUsers_ItemDataBound">
                    <ItemTemplate>
                        <tr class="user-row"
                            data-name='<%#: Eval("FullName") %>'
                            data-email='<%#: Eval("Email") %>'
                            data-phone='<%#: Eval("PhoneNumber") %>'
                            data-role='<%#: Eval("Role") %>'>
                            <td>
                                <div class="directory-user">
                                    <div class="user-avatar">
                                        <%#: string.IsNullOrWhiteSpace(Convert.ToString(Eval("FullName")))
                                            ? "?"
                                            : Convert.ToString(Eval("FullName")).Substring(0, 1).ToUpper() %>
                                    </div>
                                    <div>
                                        <strong><%#: Eval("FullName") %></strong>
                                        <small>ID: <%#: Eval("UserId") %></small>
                                    </div>
                                </div>
                            </td>
                            <td><%#: Eval("Email") %></td>
                            <td><%#: Eval("PhoneNumber") %></td>
                            <td>
                                <div class="inline-role-wrap">
                                    <asp:DropDownList
                                        ID="ddlRowRole"
                                        runat="server"
                                        CssClass="inline-role-select"
                                        onchange="previewRoleColor(this);">
                                        <asp:ListItem Value="Customer">Customer</asp:ListItem>
                                        <asp:ListItem Value="Employee">Employee</asp:ListItem>
                                        <asp:ListItem Value="Agent">Agent</asp:ListItem>
                                        <asp:ListItem Value="Admin">Admin</asp:ListItem>
                                    </asp:DropDownList>

                                    <asp:LinkButton
                                        ID="btnUpdateRole"
                                        runat="server"
                                        CommandName="UpdateRole"
                                        CommandArgument='<%# Eval("UserId") %>'
                                        CssClass="inline-role-btn"
                                        CausesValidation="false"
                                        ToolTip="Save role change"
                                        OnClientClick="return confirm('Change role for this user?');">
                                        Save
                                    </asp:LinkButton>

                                    <asp:Label
                                        ID="lblSelfTag"
                                        runat="server"
                                        CssClass="self-role-tag"
                                        Text="(You)"
                                        Visible="false" />
                                </div>
                            </td>
                            <td>
                                <span class='<%# Convert.ToBoolean(Eval("IsActive")) ? "status-badge active" : "status-badge inactive" %>'>
                                    <%#: Convert.ToBoolean(Eval("IsActive")) ? "Active" : "Inactive" %>
                                </span>
                            </td>
                            <td>
                                <%#: Eval("CreatedAt") == DBNull.Value
                                    ? "-"
                                    : Convert.ToDateTime(Eval("CreatedAt")).ToString("MMM dd, yyyy") %>
                            </td>
                            <td>
                                <div class="table-actions">
                                    <asp:LinkButton
                                        ID="btnEdit"
                                        runat="server"
                                        CommandName="EditUser"
                                        CommandArgument='<%# Eval("UserId") %>'
                                        CssClass="action-btn edit-btn"
                                        CausesValidation="false"
                                        ToolTip="Edit full user details">
                                        &#9998;
                                    </asp:LinkButton>

                                    <asp:LinkButton
                                        ID="btnDeactivate"
                                        runat="server"
                                        CommandName="DeactivateUser"
                                        CommandArgument='<%# Eval("UserId") %>'
                                        CssClass="action-btn delete-btn"
                                        CausesValidation="false"
                                        ToolTip="Deactivate user"
                                        OnClientClick="return confirm('Are you sure you want to deactivate this user?');"
                                        Visible='<%# Convert.ToBoolean(Eval("IsActive")) %>'>
                                        &#128465;
                                    </asp:LinkButton>
                                </div>
                            </td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </tbody>
        </table>

        <div id="noUsersFound" class="no-users" style="display:none;">No users found.</div>
    </div>

    <div class="directory-footer">
        <span id="userCount">Showing users</span>

        <div class="pagination">
            <asp:Repeater ID="rptPager" runat="server" OnItemCommand="rptPager_ItemCommand">
                <ItemTemplate>
                    <asp:LinkButton
                        ID="lnkPage"
                        runat="server"
                        Text='<%# Container.DataItem %>'
                        CommandName="ChangePage"
                        CommandArgument='<%# Container.DataItem %>'
                        CssClass='<%# Convert.ToInt32(Container.DataItem) == CurrentPage ? "pager-link active" : "pager-link" %>'
                        CausesValidation="false" />
                </ItemTemplate>
            </asp:Repeater>
        </div>

        <span>REKON User Management</span>
    </div>
</div>

<script type="text/javascript">
    function previewRoleColor(selectEl) {
        if (!selectEl) return;
        selectEl.className = "inline-role-select role-" + (selectEl.value || "").toLowerCase();
    }

    function filterUsers() {
        var search = document.getElementById("searchUsers").value.toLowerCase().trim();
        var role = document.getElementById("filterRole").value.toLowerCase();
        var rows = document.querySelectorAll(".user-row");
        var visibleCount = 0;

        rows.forEach(function (row) {
            var name = (row.getAttribute("data-name") || "").toLowerCase();
            var email = (row.getAttribute("data-email") || "").toLowerCase();
            var phone = (row.getAttribute("data-phone") || "").toLowerCase();
            var userRole = (row.getAttribute("data-role") || "").toLowerCase();

            var matchesSearch = name.includes(search) || email.includes(search) || phone.includes(search);
            var matchesRole = role === "" || userRole === role;

            if (matchesSearch && matchesRole) {
                row.style.display = "";
                visibleCount++;
            } else {
                row.style.display = "none";
            }
        });

        document.getElementById("userCount").textContent = "Showing " + visibleCount + " users on this page";
        document.getElementById("noUsersFound").style.display = visibleCount === 0 ? "block" : "none";
    }

    function scrollToUserForm() {
        document.getElementById("userForm").scrollIntoView({ behavior: "smooth", block: "start" });
    }

    document.addEventListener("DOMContentLoaded", function () {
        filterUsers();
    });
</script>

</asp:Content>