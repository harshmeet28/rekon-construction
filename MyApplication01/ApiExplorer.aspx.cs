using System;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using MyApplication01.Classes;

namespace MyApplication01
{
    public partial class ApiExplorer : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            int userId = RoleSecurity.RequireLogin(this);
            if (userId == 0) return;
        }

        private static bool IsLoggedIn()
        {
            return HttpContext.Current != null &&
                   HttpContext.Current.Session != null &&
                   HttpContext.Current.Session["LoginUserId"] != null;
        }

        [WebMethod(EnableSession = true)]
        public static DummyApiResponse FetchDummyPosts(string userIdFilter, string searchKeyword, int maxItems)
        {
            if (!IsLoggedIn())
            {
                return new DummyApiResponse
                {
                    Success = false,
                    Message = "Session expired. Please log in again."
                };
            }

            DummyApiService service = new DummyApiService();
            return service.GetPosts(userIdFilter, searchKeyword, maxItems);
        }

        [WebMethod(EnableSession = true)]
        public static DummyCreatePostResponse CreateDummyPost(int userId, string title, string body)
        {
            if (!IsLoggedIn())
            {
                return new DummyCreatePostResponse
                {
                    Success = false,
                    Message = "Session expired. Please log in again."
                };
            }

            DummyApiService service = new DummyApiService();
            DummyCreatePostResponse result = service.CreatePost(userId, title, body);

            // Assign sequential session IDs (101, 102, 103...) because JSONPlaceholder always returns 101
            if (result.Success && result.CreatedPost != null)
            {
                int nextId = HttpContext.Current.Session["NextDummyPostId"] == null
                    ? 101
                    : Convert.ToInt32(HttpContext.Current.Session["NextDummyPostId"]);

                result.CreatedPost.id = nextId;
                HttpContext.Current.Session["NextDummyPostId"] = nextId + 1;
                result.Message = $"POST succeeded! Created Post ID #{nextId}.";
            }

            return result;
        }

        [WebMethod(EnableSession = true)]
        public static DummyUpdatePostResponse UpdateDummyPost(int id, int userId, string title, string body)
        {
            if (!IsLoggedIn())
            {
                return new DummyUpdatePostResponse
                {
                    Success = false,
                    Message = "Session expired. Please log in again."
                };
            }

            DummyApiService service = new DummyApiService();
            return service.UpdatePost(id, userId, title, body);
        }

        [WebMethod(EnableSession = true)]
        public static DummyDeletePostResponse DeleteDummyPost(int id)
        {
            if (!IsLoggedIn())
            {
                return new DummyDeletePostResponse
                {
                    Success = false,
                    Message = "Session expired. Please log in again."
                };
            }

            DummyApiService service = new DummyApiService();
            return service.DeletePost(id);
        }
    }
}