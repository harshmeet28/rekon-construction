using System.Web.Http;

namespace MyApplication01
{
    public static class WebApiConfig
    {
        public static void Register(HttpConfiguration config)
        {
            // Enables [Route("api/...")] attributes on controllers
            config.MapHttpAttributeRoutes();

            // Default URL pattern: /api/{controller}/{id}
            config.Routes.MapHttpRoute(
                name: "DefaultApi",
                routeTemplate: "api/{controller}/{id}",
                defaults: new { id = RouteParameter.Optional }
            );

            // Return clean JSON in browsers instead of XML
            config.Formatters.Remove(config.Formatters.XmlFormatter);
        }
    }
}