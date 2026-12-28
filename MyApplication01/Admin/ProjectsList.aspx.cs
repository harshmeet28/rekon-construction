using MyApplication01.Classes.Classes;
using System;
using System.Collections.Generic;
using System.Data;
using System.Web;
using System.Web.Services;
using System.Web.UI.WebControls;

namespace MyApplication01.Admin
{
    public partial class ProjectsList : System.Web.UI.Page
    {
        public static string filename = "ProjectsList.aspx.cs";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!Page.IsPostBack)
            {
                BindDropDowns();
            }
        }

        private void BindDropDowns()
        {
            try
            {
                // 1. Bind ProjectTypes filter dropdown
                drpprojecttype.Items.Clear();
                drpprojecttype.Items.Insert(0, new ListItem("All Types", "0"));
                foreach (int r in Enum.GetValues(typeof(AddProject.ProjectTypes)))
                {
                    string text = Enum.GetName(typeof(AddProject.ProjectTypes), r).Replace("_", " ");
                    drpprojecttype.Items.Add(new ListItem(text, r.ToString()));
                }

                // 2. Bind ProjectStatuses filter dropdown
                drpprojectstatus.Items.Clear();
                drpprojectstatus.Items.Insert(0, new ListItem("All Statuses", "0"));
                foreach (int r in Enum.GetValues(typeof(AddProject.ProjectStatuses)))
                {
                    string text = Enum.GetName(typeof(AddProject.ProjectStatuses), r).Replace("_", " ");
                    drpprojectstatus.Items.Add(new ListItem(text, r.ToString()));
                }
            }
            catch (Exception ex)
            {
                new ClsException(filename, "BindDropDowns", ex);
            }
        }

        [WebMethod(EnableSession = true)]
        public static string GetProjectsList(object tableParams, string ProjectName, int ProjectType, int ProjectStatus, int CheckActive)
        {
            DataTableResultSet result = new DataTableResultSet();
            try
            {
                // 1. Parse DataTables pagination & draw counter (static factory — no "new")
                DataTableParameters dtp = DataTableParameters.Get(tableParams);
                result.draw = dtp.Draw;

                // 2. Configure AddProject filter & paging properties
                AddProject obj = new AddProject();
                obj.CheckDelete = 0; // Exclude soft-deleted records
                obj.CheckActive = CheckActive;
                obj.ProjectName = (ProjectName ?? string.Empty).Trim();
                obj.ProjectType = ProjectType;
                obj.ProjectStatus = ProjectStatus;
                obj.Skip = dtp.Start;
                obj.Take = dtp.Length;

                // 3. Get total matching count for DataTables pagination footer
                int totalCount = Convert.ToInt32(obj.TotalDataCount(obj));
                result.recordsTotal = totalCount;
                result.recordsFiltered = totalCount;

                // 4. Fetch current page of rows & format into 9 HTML table columns
                DataTable dt = obj.GetList();
                if (dt != null && dt.Rows.Count > 0)
                {
                    int sno = dtp.Start + 1;
                    foreach (DataRow row in dt.Rows)
                    {
                        string id = row["Id"].ToString();

                        int typeVal = Convert.ToInt32(row["ProjectType"]);
                        string typeText = Enum.GetName(typeof(AddProject.ProjectTypes), typeVal)?.Replace("_", " ") ?? "";

                        int statusVal = Convert.ToInt32(row["ProjectStatus"]);
                        string statusText = Enum.GetName(typeof(AddProject.ProjectStatuses), statusVal)?.Replace("_", " ") ?? "";
                        string statusBadgeClass = (statusVal == (int)AddProject.ProjectStatuses.Completed)
                            ? "rk-badge-green"
                            : (statusVal == (int)AddProject.ProjectStatuses.On_Hold ? "rk-badge-amber" : "rk-badge-blue");
                        string projectStatusBadge = $"<span class='rk-badge {statusBadgeClass}'>{statusText}</span>";

                        decimal budget = Convert.ToDecimal(row["EstimatedBudget"]);
                        string formattedBudget = budget.ToString("N2");

                        bool isActive = Convert.ToBoolean(row["IsActive"]);
                        string activeBadge = isActive
                            ? "<span class='rk-badge rk-badge-green'>Enabled</span>"
                            : "<span class='rk-badge rk-badge-red'>Disabled</span>";

                        string actionButtons = $"<a href='/Admin/AddProjects.aspx?Id={id}' class='rk-act-edit'>Edit</a> " +
                                               $"<a href='javascript:void(0);' onclick='ConfirmDeleteProject({id});' class='rk-act-del'>Delete</a>";

                        // Exact 9 columns matching <thead> in ProjectsList.aspx
                        result.data.Add(new List<string>
                        {
                            sno.ToString(),
                            HttpUtility.HtmlEncode(row["ProjectName"].ToString()),
                            HttpUtility.HtmlEncode(row["ClientName"].ToString()),
                            HttpUtility.HtmlEncode(row["Location"].ToString()),
                            typeText,
                            projectStatusBadge,
                            formattedBudget,
                            activeBadge,
                            actionButtons
                        });

                        sno++;
                    }
                }
            }
            catch (Exception ex)
            {
                new ClsException(filename, "GetProjectsList", ex);
            }
            return result.ToJSON();
        }

        [WebMethod(EnableSession = true)]
        public static string DeleteProject(long Id)
        {
            try
            {
                long currentUserId = Convert.ToInt64(HttpContext.Current.Session["UserId"] ?? HttpContext.Current.Session["AdminId"] ?? 1);
                string currentUserName = Convert.ToString(HttpContext.Current.Session["FullName"] ?? HttpContext.Current.Session["UserName"] ?? "Admin");

                AddProject obj = new AddProject();
                obj.Id = Id;
                obj.UpdatedBy = currentUserId;
                obj.UpdatedByName = currentUserName;

                if (obj.Delete())
                {
                    return "Success";
                }
                return "Failed to delete project";
            }
            catch (Exception ex)
            {
                new ClsException(filename, "DeleteProject", ex);
                return "Something went wrong";
            }
        }
    }
}   