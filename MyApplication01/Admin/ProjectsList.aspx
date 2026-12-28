<%@ Page Title="Projects List" Language="C#" MasterPageFile="~/Dashboard.Master" EnableEventValidation="false" AutoEventWireup="true" CodeBehind="ProjectsList.aspx.cs" Inherits="MyApplication01.Admin.ProjectsList" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
    <link rel="stylesheet" type="text/css" href="https://cdn.datatables.net/1.13.6/css/jquery.dataTables.min.css" />
    <script type="text/javascript" src="https://cdn.datatables.net/1.13.6/js/jquery.dataTables.min.js"></script>

    <style>
        .rk-card { background: #ffffff; border: 1px solid #e1ebe7; border-radius: 14px; padding: 28px; box-shadow: 0 4px 18px rgba(3, 47, 53, 0.04); }
        .rk-card-header { display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #e8f0ed; padding-bottom: 16px; margin-bottom: 22px; }
        .rk-card-header h2 { margin: 0; font-size: 20px; color: #032f35; }
        .rk-card-header p { margin: 4px 0 0; font-size: 13px; color: #5b7c79; }
        .rk-btn-primary { background: #075b55; color: #ffffff; border: none; padding: 10px 20px; border-radius: 8px; font-size: 14px; font-weight: 700; text-decoration: none; cursor: pointer; display: inline-flex; align-items: center; }
        .rk-btn-primary:hover { background: #0b655b; color: #ffffff; }
        .rk-btn-outline { background: #ffffff; color: #075b55; border: 1px solid #075b55; padding: 9px 18px; border-radius: 8px; font-size: 14px; font-weight: 700; cursor: pointer; }
        .rk-btn-outline:hover { background: #f0f9f6; }

        /* Filter Bar */
        .rk-filter-bar { background: #f6faf9; border: 1px solid #dcebe6; border-radius: 12px; padding: 18px; margin-bottom: 22px; display: grid; grid-template-columns: repeat(5, 1fr); gap: 14px; align-items: end; }
        .rk-field { display: flex; flex-direction: column; gap: 6px; }
        .rk-field label { font-size: 12px; font-weight: 700; color: #183b3a; }
        .rk-input { width: 100%; padding: 9px 12px; border: 1px solid #cfe0db; border-radius: 8px; font-size: 13px; color: #183b3a; background: #ffffff; outline: none; }
        .rk-input:focus { border-color: #10b995; }
        .rk-filter-btns { display: flex; gap: 8px; }

        /* DataTable & Badges */
        .rk-table-wrap { overflow-x: auto; }
        table.dataTable thead th { background: #032f35; color: #ffffff; font-size: 13px; padding: 12px 10px; border-bottom: none; }
        table.dataTable tbody td { font-size: 13px; color: #183b3a; padding: 11px 10px; vertical-align: middle; border-bottom: 1px solid #e8f0ed; }
        .rk-badge { display: inline-block; padding: 4px 10px; border-radius: 999px; font-size: 11px; font-weight: 700; }
        .rk-badge-green { background: #dcfce7; color: #166534; }
        .rk-badge-red { background: #fee2e2; color: #991b1b; }
        .rk-badge-blue { background: #e0f2fe; color: #075985; }
        .rk-badge-amber { background: #fef3c7; color: #92400e; }
        .rk-act-edit { background: #075b55; color: #fff; padding: 5px 11px; border-radius: 6px; text-decoration: none; font-size: 12px; font-weight: 700; margin-right: 4px; display: inline-block; }
        .rk-act-edit:hover { background: #0b655b; color: #fff; }
        .rk-act-del { background: #dc2626; color: #fff; padding: 5px 11px; border-radius: 6px; text-decoration: none; font-size: 12px; font-weight: 700; display: inline-block; }
        .rk-act-del:hover { background: #b91c1c; color: #fff; }

        /* Delete Confirmation Modal */
        .rk-del-btns { display: flex; gap: 10px; justify-content: center; }
        .rk-btn-danger { background: #dc2626; color: #fff; border: none; padding: 10px 22px; border-radius: 8px; font-size: 14px; font-weight: 700; cursor: pointer; }
        .rk-btn-danger:hover { background: #b91c1c; }

        @media (max-width: 1050px) { .rk-filter-bar { grid-template-columns: repeat(2, 1fr); } }
        @media (max-width: 600px) { .rk-filter-bar { grid-template-columns: 1fr; } }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="rk-card">
        <div class="rk-card-header">
            <div>
                <h2>Construction Projects</h2>
                <p>Manage active sites, client assignments, budgets, and project statuses</p>
            </div>
            <a href="/Admin/AddProjects.aspx" class="rk-btn-primary">+ Add New Project</a>
        </div>

        <%-- Filter Bar --%>
        <div class="rk-filter-bar">
            <div class="rk-field">
                <label>Project Name</label>
                <asp:TextBox ID="txtsearchname" autocomplete="off" CssClass="rk-input" placeholder="Search by project name..." runat="server" />
            </div>

            <div class="rk-field">
                <label>Project Type</label>
                <asp:DropDownList ID="drpprojecttype" CssClass="rk-input" runat="server">
                    <asp:ListItem Text="All Types" Value="0" />
                </asp:DropDownList>
            </div>

            <div class="rk-field">
                <label>Project Status</label>
                <asp:DropDownList ID="drpprojectstatus" CssClass="rk-input" runat="server">
                    <asp:ListItem Text="All Statuses" Value="0" />
                </asp:DropDownList>
            </div>

            <div class="rk-field">
                <label>Active State</label>
                <asp:DropDownList ID="drpisactive" CssClass="rk-input" runat="server">
                    <asp:ListItem Text="All" Value="2" />
                    <asp:ListItem Text="Enabled" Value="1" />
                    <asp:ListItem Text="Disabled" Value="0" />
                </asp:DropDownList>
            </div>

            <div class="rk-filter-btns">
                <button type="button" class="rk-btn-primary" onclick="BindProjectsTable();">Search</button>
                <button type="button" class="rk-btn-outline" onclick="ResetFilters();">Reset</button>
            </div>
        </div>

        <%-- Server-Side DataTable (9 columns — must match List<string> count in C#) --%>
        <div class="rk-table-wrap">
            <table id="tblProjects" class="display" style="width: 100%;">
                <thead>
                    <tr>
                        <th>S.No</th>
                        <th>Project Name</th>
                        <th>Client</th>
                        <th>Location</th>
                        <th>Type</th>
                        <th>Project Status</th>
                        <th>Est. Budget</th>
                        <th>Active</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody></tbody>
            </table>
        </div>
    </div>

    <%-- REKON Delete Confirmation Modal --%>
    <div id="rkDeleteModal" class="rk-loader-overlay" role="dialog" aria-modal="true">
        <div class="rk-alert-box">
            <div class="rk-alert-title">Confirm Project Deletion</div>
            <div class="rk-alert-msg">Are you sure you want to remove this construction project?</div>
            <div class="rk-del-btns">
                <button type="button" id="btnConfirmDelete" class="rk-btn-danger">Yes, Delete</button>
                <button type="button" id="btnCancelDelete" class="rk-btn-outline">Cancel</button>
            </div>
        </div>
    </div>

    <script type="text/javascript">
        var projectsTable;

        $(document).ready(function () {
            BindProjectsTable();
        });

        function BindProjectsTable() {
            if ($.fn.DataTable.isDataTable('#tblProjects')) {
                $('#tblProjects').DataTable().destroy();
            }

            projectsTable = $('#tblProjects').DataTable({
                processing: true,
                serverSide: true,
                searching: false,
                ordering: false,
                pageLength: 10,
                ajax: function (data, callback, settings) {
                    var payload = {
                        tableParams: data,
                        ProjectName: $("#<%=txtsearchname.ClientID%>").val().trim(),
                        ProjectType: parseInt($("#<%=drpprojecttype.ClientID%>").val()) || 0,
                        ProjectStatus: parseInt($("#<%=drpprojectstatus.ClientID%>").val()) || 0,
                        CheckActive: parseInt($("#<%=drpisactive.ClientID%>").val())
                    };

                    $.ajax({
                        type: "POST",
                        url: "ProjectsList.aspx/GetProjectsList",
                        contentType: "application/json; charset=utf-8",
                        dataType: "json",
                        data: JSON.stringify(payload),
                        success: function (response) {
                            var jsonResult = JSON.parse(response.d);
                            callback(jsonResult);
                        },
                        error: function (xhr) {
                            AlertConfirmWithoutReload("Error loading projects: " + xhr.statusText);
                        }
                    });
                }
            });
        }

        function ResetFilters() {
            $("#<%=txtsearchname.ClientID%>").val("");
            $("#<%=drpprojecttype.ClientID%>").val("0");
            $("#<%=drpprojectstatus.ClientID%>").val("0");
            $("#<%=drpisactive.ClientID%>").val("2");
            BindProjectsTable();
        }

        function ConfirmDeleteProject(id) {
            var modal = document.getElementById("rkDeleteModal");
            modal.classList.add("is-active");

            document.getElementById("btnCancelDelete").onclick = function () {
                modal.classList.remove("is-active");
            };

            document.getElementById("btnConfirmDelete").onclick = function () {
                modal.classList.remove("is-active");
                $.ajax({
                    type: "POST",
                    url: "ProjectsList.aspx/DeleteProject",
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    data: JSON.stringify({ Id: id }),
                    success: function (response) {
                        if (response.d === "Success") {
                            AlertConfirmWithoutReload("Project Deleted Successfully");
                            projectsTable.ajax.reload(null, false);
                        } else {
                            AlertConfirmWithoutReload(response.d);
                        }
                    },
                    error: function () {
                        AlertConfirmWithoutReload("Something went wrong while deleting.");
                    }
                });
            };
        }
    </script>
</asp:Content>