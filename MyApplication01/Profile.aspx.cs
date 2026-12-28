using System;
using System.IO;
using System.Linq;
using System.Web.UI;
using MyApplication01.Classes;
using MyApplication01.Classes.Repository;

namespace MyApplication01
{
    public partial class Profile : Page
    {
        private static readonly string[] AllowedImageExts = { ".jpg", ".jpeg", ".png", ".webp" };
        private const int MaxPhotoBytes = 2 * 1024 * 1024; // Matches Profile.aspx label (or change both to 5 MB)

        protected void Page_Load(object sender, EventArgs e)
        {
            int userId = RoleSecurity.RequireLogin(this);
            if (userId == 0) return;

            string role = Convert.ToString(Session["LoginRole"]);
            pnlEmployeeSection.Visible = role.Equals("Employee", StringComparison.OrdinalIgnoreCase);
            pnlAgentSection.Visible = role.Equals("Agent", StringComparison.OrdinalIgnoreCase);
            pnlCustomerSection.Visible = role.Equals("Customer", StringComparison.OrdinalIgnoreCase);

            if (!IsPostBack)
                LoadProfile(userId);
        }

        private void LoadProfile(int userId)
        {
            UserProfile p = new UserProfile { UserId = userId };
            if (!p.GetRecord()) return;

            lblHeaderName.Text = p.FullName;
            lblHeaderRole.Text = p.Role;
            txtFullName.Text = p.FullName;
            txtEmail.Text = p.Email;
            txtPhone.Text = p.PhoneNumber;
            if (!string.IsNullOrWhiteSpace(p.PhotoPath))
                imgPreview.Src = ResolveUrl(p.PhotoPath);

            SetDropDown(ddlGender, p.Gender);
            if (p.DateOfBirth.HasValue)
                txtDob.Text = p.DateOfBirth.Value.ToString("yyyy-MM-dd");

            txtAddress.Text = p.AddressLine;
            txtCity.Text = p.City;
            SetDropDown(ddlState, p.State);
            txtPincode.Text = p.Pincode;
            txtPan.Text = p.PanNumber;
            txtGstin.Text = p.GstinNumber;
            txtBio.Text = p.Bio;
            txtEmployeeCode.Text = p.EmployeeCode;
            txtDepartment.Text = p.Department;
            txtDesignation.Text = p.Designation;
            txtAgencyName.Text = p.AgencyName;
            txtRera.Text = p.ReraLicenseNo;
            txtExperience.Text = p.ExperienceYears?.ToString() ?? "";
            SetDropDown(ddlPrefCategory, p.PreferredCategory);
            txtPrefBudget.Text = p.PreferredBudgetINR?.ToString("0") ?? "";

            litCompletion.Text = p.CompletionPercent.ToString();
            barFill.Style["width"] = p.CompletionPercent + "%";
        }

        protected void btnSaveProfile_Click(object sender, EventArgs e)
        {
            int userId = RoleSecurity.RequireLogin(this);
            if (userId == 0) return;
            string role = Convert.ToString(Session["LoginRole"]);

            string savedPhotoPath = null;
            if (fuPhoto.HasFile)
            {
                string ext = Path.GetExtension(fuPhoto.FileName).ToLowerInvariant();
                if (!AllowedImageExts.Contains(ext)) { ShowAlert("Unsupported image type. Use JPG, PNG, or WEBP.", false); return; }
                if (fuPhoto.PostedFile.ContentLength > MaxPhotoBytes) { ShowAlert("Profile photo exceeds the size limit.", false); return; }

                string folderRel = "~/Uploads/Profiles/";
                string folderAbs = Server.MapPath(folderRel);
                if (!Directory.Exists(folderAbs)) Directory.CreateDirectory(folderAbs);

                string fileName = $"user_{userId}_{Guid.NewGuid():N}{ext}";
                fuPhoto.SaveAs(Path.Combine(folderAbs, fileName));
                savedPhotoPath = folderRel + fileName;
            }

            DateTime dob;
            int exp;
            decimal budget;

            UserProfile profile = new UserProfile
            {
                UserId = userId,
                FullName = txtFullName.Text.Trim(),
                PhoneNumber = txtPhone.Text.Trim(),
                PhotoPath = savedPhotoPath,
                Gender = ddlGender.SelectedValue,
                DateOfBirth = DateTime.TryParse(txtDob.Text.Trim(), out dob) ? dob : (DateTime?)null,
                AddressLine = txtAddress.Text.Trim(),
                City = txtCity.Text.Trim(),
                State = ddlState.SelectedValue,
                Pincode = txtPincode.Text.Trim(),
                PanNumber = txtPan.Text.Trim(),
                GstinNumber = txtGstin.Text.Trim(),
                Bio = txtBio.Text.Trim(),
                EmployeeCode = txtEmployeeCode.Text.Trim(),
                Department = txtDepartment.Text.Trim(),
                Designation = txtDesignation.Text.Trim(),
                AgencyName = txtAgencyName.Text.Trim(),
                ReraLicenseNo = txtRera.Text.Trim(),
                ExperienceYears = int.TryParse(txtExperience.Text.Trim(), out exp) ? exp : (int?)null,
                PreferredCategory = ddlPrefCategory.SelectedValue,
                PreferredBudgetINR = decimal.TryParse(txtPrefBudget.Text.Trim(), out budget) ? budget : (decimal?)null
            };

            string result = RepProfile.SaveProfile(profile, role);
            if (result == "success")
            {
                Session["LoginName"] = profile.FullName;
                LoadProfile(userId);
                ShowAlert($"Profile saved successfully! Completion: {profile.CompletionPercent}%.", true);
            }
            else
            {
                ShowAlert(result, false);
            }
        }

        private static void SetDropDown(System.Web.UI.WebControls.DropDownList ddl, string value)
        {
            if (string.IsNullOrEmpty(value)) return;
            var item = ddl.Items.FindByValue(value);
            if (item != null) ddl.SelectedValue = item.Value;
        }

        private void ShowAlert(string message, bool isSuccess)
        {
            pnlAlert.Visible = true;
            pnlAlert.CssClass = isSuccess ? "pf-alert pf-alert-ok" : "pf-alert pf-alert-err";
            lblAlert.Text = message;
        }
    }
}