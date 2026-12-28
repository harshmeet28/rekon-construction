using System;
using System.IO;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace MyApplication01.Admin
{
    public partial class AddProjects : System.Web.UI.Page
    {
        public static string filename = "AddProjects.aspx.cs";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!Page.IsPostBack)
            {
                ViewState["Id"] = "";
                BindDropDowns();

                if (Request.QueryString["Id"] != null && !string.IsNullOrEmpty(Request.QueryString["Id"].ToString()))
                {
                    string id = Request.QueryString["Id"].ToString();
                    ViewState["Id"] = id;
                    hdnid.Value = id;
                    lblHeading.InnerText = "Update Construction Project";
                    btnSave.Text = "Update Project";
                    BindRecord();
                }
            }
        }

        private void BindDropDowns()
        {
            try
            {
                // 1. Bind AddProject.ProjectTypes enum -> drpprojecttype
                drpprojecttype.Items.Clear();
                drpprojecttype.Items.Insert(0, new ListItem("Select Project Type", "0"));
                foreach (int r in Enum.GetValues(typeof(AddProject.ProjectTypes)))
                {
                    string text = Enum.GetName(typeof(AddProject.ProjectTypes), r).Replace("_", " ");
                    drpprojecttype.Items.Add(new ListItem(text, r.ToString()));
                }

                // 2. Bind AddProject.ProjectStatuses enum -> drpprojectstatus
                drpprojectstatus.Items.Clear();
                drpprojectstatus.Items.Insert(0, new ListItem("Select Status", "0"));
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

        public void BindRecord()
        {
            try
            {
                if (ViewState["Id"].ToString() != "")
                {
                    AddProject obj = new AddProject();
                    obj.Id = Convert.ToInt64(ViewState["Id"].ToString());
                    obj.CheckDelete = 0; // Do not load soft-deleted records

                    if (obj.GetRecord())
                    {
                        txtprojectname.Text = obj.ProjectName;
                        txtclientname.Text = obj.ClientName;
                        txtlocation.Text = obj.Location;
                        drpprojecttype.SelectedValue = obj.ProjectType.ToString();
                        drpprojectstatus.SelectedValue = obj.ProjectStatus.ToString();
                        txtbudget.Text = obj.EstimatedBudget.ToString("0.00");
                        txtstartdate.Text = obj.StartDate.ToString("yyyy-MM-dd");
                        txtdescription.Text = obj.Description;
                        drpisactive.SelectedValue = obj.IsActive.ToString().ToLower();
                        hdnEditImage.Value = obj.SiteImage;

                        if (!string.IsNullOrEmpty(obj.SiteImage))
                        {
                            imgPreview.ImageUrl = "/Admin/Images/ProjectImage/" + obj.SiteImage;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                new ClsException(filename, "BindRecord", ex);
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            try
            {
                // 1. Server-side validation
                decimal budget = 0;
                DateTime startDate = DateTime.UtcNow;

                if (string.IsNullOrEmpty(txtprojectname.Text.Trim()))
                {
                    Page.ClientScript.RegisterStartupScript(this.GetType(), "AlertMsg", "AlertConfirmWithoutReload('Please enter Project Name');", true);
                    return;
                }
                if (string.IsNullOrEmpty(txtclientname.Text.Trim()))
                {
                    Page.ClientScript.RegisterStartupScript(this.GetType(), "AlertMsg", "AlertConfirmWithoutReload('Please enter Client Name');", true);
                    return;
                }
                if (string.IsNullOrEmpty(txtlocation.Text.Trim()))
                {
                    Page.ClientScript.RegisterStartupScript(this.GetType(), "AlertMsg", "AlertConfirmWithoutReload('Please enter Site Location');", true);
                    return;
                }
                if (drpprojecttype.SelectedValue == "0")
                {
                    Page.ClientScript.RegisterStartupScript(this.GetType(), "AlertMsg", "AlertConfirmWithoutReload('Please select Project Type');", true);
                    return;
                }
                if (drpprojectstatus.SelectedValue == "0")
                {
                    Page.ClientScript.RegisterStartupScript(this.GetType(), "AlertMsg", "AlertConfirmWithoutReload('Please select Project Status');", true);
                    return;
                }
                if (!decimal.TryParse(txtbudget.Text.Trim(), out budget) || budget <= 0)
                {
                    Page.ClientScript.RegisterStartupScript(this.GetType(), "AlertMsg", "AlertConfirmWithoutReload('Please enter a valid Estimated Budget');", true);
                    return;
                }
                if (!DateTime.TryParse(txtstartdate.Text.Trim(), out startDate))
                {
                    Page.ClientScript.RegisterStartupScript(this.GetType(), "AlertMsg", "AlertConfirmWithoutReload('Please select a valid Start Date');", true);
                    return;
                }

                // 2. Read current logged-in Admin ID & Name from Session
                long currentUserId = Convert.ToInt64(Session["UserId"] ?? Session["AdminId"] ?? 1);
                string currentUserName = Convert.ToString(Session["FullName"] ?? Session["UserName"] ?? "Admin");

                // 3. Initialize Model (if editing, hydrate existing DB values first!)
                AddProject obj = new AddProject();
                if (hdnid.Value != "")
                {
                    obj.Id = Convert.ToInt64(hdnid.Value);
                    obj.GetRecord();
                }

                // 4. Map Form Controls -> Model Properties
                obj.ProjectName = txtprojectname.Text.Trim();
                obj.ClientName = txtclientname.Text.Trim();
                obj.Location = txtlocation.Text.Trim();
                obj.ProjectType = Convert.ToInt32(drpprojecttype.SelectedValue);
                obj.ProjectStatus = Convert.ToInt32(drpprojectstatus.SelectedValue);
                obj.EstimatedBudget = budget;
                obj.StartDate = startDate;
                obj.Description = txtdescription.Text.Trim();
                obj.IsActive = Convert.ToBoolean(drpisactive.SelectedValue);
                obj.SiteImage = hdnEditImage.Value;
                obj.UpdatedBy = currentUserId;
                obj.UpdatedByName = currentUserName;

                // 5. Handle Optional Site Image Upload
                if (flpimage.HasFile)
                {
                    string fileExt = Path.GetExtension(flpimage.FileName).ToLower();
                    if (fileExt == ".jpeg" || fileExt == ".jpg" || fileExt == ".png" || fileExt == ".webp")
                    {
                        string folderPath = Server.MapPath("~/Admin/Images/ProjectImage/");
                        if (!Directory.Exists(folderPath))
                        {
                            Directory.CreateDirectory(folderPath);
                        }
                        string uploadFileName = DateTime.Now.ToFileTimeUtc().ToString() + fileExt;
                        flpimage.SaveAs(Path.Combine(folderPath, uploadFileName));
                        obj.SiteImage = uploadFileName;
                    }
                }

                // 6. Insert (hdnid == "") OR Update (hdnid != "")
                if (hdnid.Value == "")
                {
                    obj.CreatedBy = currentUserId;
                    obj.CreatedByName = currentUserName;
                    obj.CreatedDate = DateTime.UtcNow;
                    obj.UpdatedDate = DateTime.UtcNow;

                    if (obj.Add())
                    {
                        Page.ClientScript.RegisterStartupScript(this.GetType(), "AlertMsg", "AlertConfirmWithoutReload('Project Saved Successfully', '/Admin/ProjectsList.aspx');", true);
                    }
                    else
                    {
                        Page.ClientScript.RegisterStartupScript(this.GetType(), "AlertMsg", "AlertConfirmWithoutReload('Could not save project. Check dbo.Errors.');", true);
                    }
                }
                else
                {
                    obj.UpdatedDate = DateTime.UtcNow;

                    if (obj.Update())
                    {
                        Page.ClientScript.RegisterStartupScript(this.GetType(), "AlertMsg", "AlertConfirmWithoutReload('Project Updated Successfully', '/Admin/ProjectsList.aspx');", true);
                    }
                    else
                    {
                        Page.ClientScript.RegisterStartupScript(this.GetType(), "AlertMsg", "AlertConfirmWithoutReload('Could not update project. Check dbo.Errors.');", true);
                    }
                }
            }
            catch (Exception ex)
            {
                new ClsException(filename, "btnSave_Click", ex);
                Page.ClientScript.RegisterStartupScript(this.GetType(), "AlertMsg", "AlertConfirmWithoutReload('Something went wrong while saving.');", true);
            }
        }
    }
}