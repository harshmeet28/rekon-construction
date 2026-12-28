using System;
using System.Data;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using MyApplication01.Classes;
using MyApplication01.Classes.Repository;

namespace MyApplication01.Customer
{
    public partial class ArchitectureStore : Page
    {
        protected const string FallbackProjectImage =
            "https://images.unsplash.com/photo-1503387762-592deb58ef4e?auto=format&fit=crop&w=900&q=80";

        protected int SelectedCategoryId { get; set; }
        protected bool HasProjects { get; private set; }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!RoleSecurity.RequireRoles(this, "Customer", "Agent", "Admin")) return;

            int catId;
            if (int.TryParse(Request.QueryString["cat"], out catId) && catId > 0)
                SelectedCategoryId = catId;

            if (!IsPostBack)
            {
                BindCategories();
                BindProjects(SelectedCategoryId, null);
            }
        }

        private void BindCategories()
        {
            rptCategories.DataSource = RepStore.GetCategories();
            rptCategories.DataBind();
        }

        private void BindProjects(int categoryId, string search)
        {
            DataTable dt = RepStore.GetProjects(categoryId, search);
            HasProjects = dt != null && dt.Rows.Count > 0;
            rptStoreProjects.DataSource = dt;
            rptStoreProjects.DataBind();
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            if (!RoleSecurity.RequireRoles(this, "Customer", "Agent", "Admin")) return;
            BindCategories();
            BindProjects(SelectedCategoryId, txtSearch.Text);
        }

        [WebMethod(EnableSession = true)]
        public static StoreActionResultDto AddProjectToCart(int projectId)
        {
            int userId;
            try
            {
                userId = RoleSecurity.RequireApiRoles("Customer", "Agent", "Admin");
            }
            catch (HttpException ex)
            {
                return new StoreActionResultDto { Success = false, Message = ex.Message };
            }

            string role = Convert.ToString(HttpContext.Current.Session["LoginRole"]);
            return RepStore.AddProjectToCart(userId, role, projectId);
        }

        protected string ResolveImage(object urlObj)
        {
            string url = urlObj == null ? string.Empty : Convert.ToString(urlObj).Trim();
            if (string.IsNullOrEmpty(url))
                return FallbackProjectImage;

            bool isHttp = url.StartsWith("http://", StringComparison.OrdinalIgnoreCase)
                       || url.StartsWith("https://", StringComparison.OrdinalIgnoreCase);

            // Reject unexpected URI schemes such as javascript: or data:
            if (!isHttp && url.Contains(":"))
                return FallbackProjectImage;

            return isHttp ? url : ResolveUrl(url);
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