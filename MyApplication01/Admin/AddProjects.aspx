<%@ Page Title="Manage Project" Language="C#" MasterPageFile="~/Dashboard.Master" EnableEventValidation="false" AutoEventWireup="true" CodeBehind="AddProjects.aspx.cs" Inherits="MyApplication01.Admin.AddProjects" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .rk-card { background: #ffffff; border: 1px solid #e1ebe7; border-radius: 14px; padding: 28px; box-shadow: 0 4px 18px rgba(3, 47, 53, 0.04); }
        .rk-card-header { display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #e8f0ed; padding-bottom: 16px; margin-bottom: 24px; }
        .rk-card-header h2 { margin: 0; font-size: 20px; color: #032f35; }
        .rk-card-header p { margin: 4px 0 0; font-size: 13px; color: #5b7c79; }
        .rk-req { color: #dc2626; font-weight: bold; }
        .rk-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 20px; }
        .rk-span-2 { grid-column: span 2; }
        .rk-span-3 { grid-column: span 3; }
        .rk-field { display: flex; flex-direction: column; gap: 6px; }
        .rk-field label { font-size: 13px; font-weight: 700; color: #183b3a; }
        .rk-input { width: 100%; padding: 10px 12px; border: 1px solid #cfe0db; border-radius: 8px; font-size: 14px; color: #183b3a; background: #fbfdfc; outline: none; transition: border-color 0.15s; }
        .rk-input:focus { border-color: #10b995; background: #ffffff; }
        .rk-img-box { display: flex; align-items: center; gap: 14px; margin-top: 4px; }
        .rk-preview { width: 84px; height: 84px; object-fit: cover; border-radius: 10px; border: 1px solid #cfe0db; background: #f3f7f6; }
        .rk-actions { display: flex; gap: 12px; margin-top: 26px; padding-top: 20px; border-top: 1px solid #e8f0ed; }
        .rk-btn-primary { background: #075b55; color: #ffffff; border: none; padding: 11px 24px; border-radius: 8px; font-size: 14px; font-weight: 700; cursor: pointer; }
        .rk-btn-primary:hover { background: #0b655b; }
        .rk-btn-outline { background: #ffffff; color: #075b55; border: 1px solid #075b55; padding: 10px 22px; border-radius: 8px; font-size: 14px; font-weight: 700; text-decoration: none; display: inline-flex; align-items: center; }
        .rk-btn-outline:hover { background: #f0f9f6; }
        @media (max-width: 900px) { .rk-grid { grid-template-columns: 1fr; } .rk-span-2, .rk-span-3 { grid-column: span 1; } }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <%-- Hidden fields preserve edit state across PostBacks --%>
    <asp:HiddenField ID="hdnid" runat="server" />
    <input type="hidden" id="hdnEditImage" value="" runat="server" />

    <div class="rk-card">
        <div class="rk-card-header">
            <div>
                <h2 id="lblHeading" runat="server">Add Construction Project</h2>
                <p>Fields marked with <span class="rk-req">*</span> are required</p>
            </div>
            <a href="/Admin/ProjectsList.aspx" class="rk-btn-outline">&larr; Back to Projects</a>
        </div>

        <div class="rk-grid">
            <div class="rk-field">
                <label>Project Name <span class="rk-req">*</span></label>
                <asp:TextBox ID="txtprojectname" autocomplete="off" CssClass="rk-input" MaxLength="150" placeholder="e.g., Skyview Commercial Tower" runat="server" />
            </div>

            <div class="rk-field">
                <label>Client Name <span class="rk-req">*</span></label>
                <asp:TextBox ID="txtclientname" autocomplete="off" CssClass="rk-input" MaxLength="150" placeholder="e.g., Apex Developers Ltd." runat="server" />
            </div>

            <div class="rk-field">
                <label>Site Location <span class="rk-req">*</span></label>
                <asp:TextBox ID="txtlocation" autocomplete="off" CssClass="rk-input" MaxLength="250" placeholder="e.g., Sector 67, Mohali" runat="server" />
            </div>

            <div class="rk-field">
                <label>Project Type <span class="rk-req">*</span></label>
                <asp:DropDownList ID="drpprojecttype" CssClass="rk-input" runat="server">
                    <asp:ListItem Text="Select Project Type" Value="0" />
                </asp:DropDownList>
            </div>

            <div class="rk-field">
                <label>Project Status <span class="rk-req">*</span></label>
                <asp:DropDownList ID="drpprojectstatus" CssClass="rk-input" runat="server">
                    <asp:ListItem Text="Select Status" Value="0" />
                </asp:DropDownList>
            </div>

            <div class="rk-field">
                <label>Estimated Budget <span class="rk-req">*</span></label>
                <asp:TextBox ID="txtbudget" autocomplete="off" CssClass="rk-input" TextMode="Number" step="0.01" placeholder="e.g., 2500000.00" runat="server" />
            </div>

            <div class="rk-field">
                <label>Start Date <span class="rk-req">*</span></label>
                <asp:TextBox ID="txtstartdate" CssClass="rk-input" TextMode="Date" runat="server" />
            </div>

            <div class="rk-field">
                <label>Active Status <span class="rk-req">*</span></label>
                <asp:DropDownList ID="drpisactive" CssClass="rk-input" runat="server">
                    <asp:ListItem Text="Enabled" Value="true" />
                    <asp:ListItem Text="Disabled" Value="false" />
                </asp:DropDownList>
            </div>

            <div class="rk-field">
                <label>Site Blueprint / Photo</label>
                <div class="rk-img-box">
                    <asp:FileUpload ID="flpimage" CssClass="rk-input" runat="server" />
                    <asp:Image ID="imgPreview" CssClass="rk-preview" ImageUrl="/Admin/Images/no-image.png" runat="server" />
                </div>
            </div>

            <div class="rk-field rk-span-3">
                <label>Project Scope &amp; Description</label>
                <asp:TextBox ID="txtdescription" autocomplete="off" CssClass="rk-input" TextMode="MultiLine" Rows="3" MaxLength="500" placeholder="Enter key construction milestones, area sq. ft., or notes..." runat="server" />
            </div>
        </div>

        <div class="rk-actions">
            <asp:Button ID="btnSave" runat="server" CssClass="rk-btn-primary" OnClientClick="return SaveProject();" OnClick="btnSave_Click" Text="Save Project" />
            <a href="/Admin/ProjectsList.aspx" class="rk-btn-outline">Cancel</a>
        </div>
    </div>

    <script type="text/javascript">
function SaveProject() {
            var projectName = $("#<%=txtprojectname.ClientID%>").val().trim();
            var clientName = $("#<%=txtclientname.ClientID%>").val().trim();
            var location = $("#<%=txtlocation.ClientID%>").val().trim();
            var projectType = $("#<%=drpprojecttype.ClientID%>").val();
            var projectStatus = $("#<%=drpprojectstatus.ClientID%>").val();
            var budget = $("#<%=txtbudget.ClientID%>").val().trim();
            var startDate = $("#<%=txtstartdate.ClientID%>").val();

            if (projectName === "") {
                AlertConfirmWithoutReload("Please enter Project Name");
                return false;
            }
            if (clientName === "") {
                AlertConfirmWithoutReload("Please enter Client Name");
                return false;
            }
            if (location === "") {
                AlertConfirmWithoutReload("Please enter Site Location");
                return false;
            }
            if (projectType === "0" || !projectType) {
                AlertConfirmWithoutReload("Please select Project Type");
                return false;
            }
            if (projectStatus === "0" || !projectStatus) {
                AlertConfirmWithoutReload("Please select Project Status");
                return false;
            }
            if (budget === "" || parseFloat(budget) <= 0) {
                AlertConfirmWithoutReload("Please enter a valid Estimated Budget");
                return false;
            }
            if (startDate === "") {
                AlertConfirmWithoutReload("Please select a Start Date");
                return false;
            }
            return true;
        }
    </script>
</asp:Content>