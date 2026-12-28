using System;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using MyApplication01.Classes;

namespace MyApplication01
{
    public partial class apiMap : Page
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
        public static DummyUserListResponse FetchUsers(string searchKeyword, int maxItems)
        {
            if (!IsLoggedIn())
            {
                return new DummyUserListResponse
                {
                    Success = false,
                    Message = "Session expired. Please log in again."
                };
            }

            DummyUserService service = new DummyUserService();
            return service.GetUsers(searchKeyword, maxItems);
        }

        [WebMethod(EnableSession = true)]
        public static GoogleMapResponse LoadUserMap(double lat, double lng, string userName, string city)
        {
            if (!IsLoggedIn())
            {
                return new GoogleMapResponse
                {
                    Success = false,
                    Message = "Session expired. Please log in again."
                };
            }

            DummyUserService service = new DummyUserService();
            return service.GetGoogleMapData(lat, lng, userName, city);
        }

        [WebMethod(EnableSession = true)]
        public static DummyUserActionResponse UpdateUser(
            int id, string firstName, string lastName, int age,
            string gender, string city, string companyName, string title)
        {
            if (!IsLoggedIn())
            {
                return new DummyUserActionResponse
                {
                    Success = false,
                    Message = "Session expired. Please log in again."
                };
            }

            DummyUserService service = new DummyUserService();
            return service.UpdateUser(id, firstName, lastName, age, gender, city, companyName, title);
        }

        [WebMethod(EnableSession = true)]
        public static DummyUserActionResponse DeleteUser(int id)
        {
            if (!IsLoggedIn())
            {
                return new DummyUserActionResponse
                {
                    Success = false,
                    Message = "Session expired. Please log in again."
                };
            }

            DummyUserService service = new DummyUserService();
            return service.DeleteUser(id);
        }
    }
}