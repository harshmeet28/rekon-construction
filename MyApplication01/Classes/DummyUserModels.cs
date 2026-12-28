using System.Collections.Generic;

namespace MyApplication01.Classes
{
    public class DummyCoordinates
    {
        public double lat { get; set; }
        public double lng { get; set; }
    }

    public class DummyAddress
    {
        public string address { get; set; }
        public string city { get; set; }
        public string state { get; set; }
        public string country { get; set; }
        public DummyCoordinates coordinates { get; set; }
    }

    public class DummyCompany
    {
        public string department { get; set; }
        public string name { get; set; }
        public string title { get; set; }
    }

    // Matches each item inside the "users" array from https://dummyjson.com/users
    public class DummyUser
    {
        public int id { get; set; }
        public string firstName { get; set; }
        public string lastName { get; set; }
        public int age { get; set; }
        public string gender { get; set; }
        public string email { get; set; }
        public string image { get; set; }
        public DummyAddress address { get; set; }
        public DummyCompany company { get; set; }
    }

    // Matches the root JSON object: { "users": [...], "total": 208 }
    public class DummyUsersRoot
    {
        public List<DummyUser> users { get; set; }
        public int total { get; set; }
    }

    // Clean response returned from C# to AJAX for GET
    public class DummyUserListResponse
    {
        public bool Success { get; set; }
        public string Message { get; set; }
        public string DataSource { get; set; }
        public int TotalCount { get; set; }
        public List<DummyUser> Users { get; set; }

        public DummyUserListResponse()
        {
            Users = new List<DummyUser>();
        }
    }

    // Clean response returned from C# to AJAX for PUT / DELETE
    public class DummyUserActionResponse
    {
        public bool Success { get; set; }
        public string Message { get; set; }
        public int AffectedId { get; set; }
        public DummyUser User { get; set; }
    }

    // Response returned from C# after requesting Google Maps data with lat & lng
    public class GoogleMapResponse
    {
        public bool Success { get; set; }
        public string Message { get; set; }
        public double Lat { get; set; }
        public double Lng { get; set; }
        public string MapEmbedUrl { get; set; }
        public string ResolvedAddress { get; set; }

    }


}