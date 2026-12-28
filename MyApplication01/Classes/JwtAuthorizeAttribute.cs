using System;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Security.Claims;
using System.Web.Http.Controllers;
using System.Web.Http.Filters;

namespace MyApplication01.Classes
{
    [AttributeUsage(AttributeTargets.Class | AttributeTargets.Method, AllowMultiple = false)]
    public class JwtAuthorizeAttribute : AuthorizationFilterAttribute
    {
        private readonly string[] _allowedRoles;

        public JwtAuthorizeAttribute(params string[] allowedRoles)
        {
            _allowedRoles = allowedRoles ?? new string[0];
        }

        public override void OnAuthorization(HttpActionContext actionContext)
        {
            string token = ExtractToken(actionContext.Request);
            ClaimsPrincipal principal = JwtTokenService.ValidateToken(token);

            if (principal == null)
            {
                actionContext.Response = actionContext.Request.CreateResponse(
                    HttpStatusCode.Unauthorized,
                    new { success = false, message = "Unauthorized: Missing or expired JWT token." }
                );
                return;
            }

            if (_allowedRoles.Length > 0)
            {
                string userRole = JwtTokenService.GetRole(principal);
                bool hasRole = _allowedRoles.Any(r =>
                    r.Equals(userRole, StringComparison.OrdinalIgnoreCase));

                if (!hasRole)
                {
                    actionContext.Response = actionContext.Request.CreateResponse(
                        HttpStatusCode.Forbidden,
                        new
                        {
                            success = false,
                            message = $"Forbidden: Role '{userRole}' does not have permission for this action."
                        }
                    );
                    return;
                }
            }

            // Make verified identity available inside the controller via User
            actionContext.RequestContext.Principal = principal;
        }

        private static string ExtractToken(HttpRequestMessage request)
        {
            // 1. Check Authorization: Bearer <token> header (Postman / Mobile / External)
            if (request.Headers.Authorization != null &&
                request.Headers.Authorization.Scheme.Equals("Bearer", StringComparison.OrdinalIgnoreCase) &&
                !string.IsNullOrWhiteSpace(request.Headers.Authorization.Parameter))
            {
                return request.Headers.Authorization.Parameter.Trim();
            }

            // 2. Fallback to HttpOnly REKON_JWT cookie (Browser Web Forms + AJAX)
            var cookieHeader = request.Headers.GetCookies(JwtTokenService.CookieName).FirstOrDefault();
            var cookie = cookieHeader?[JwtTokenService.CookieName];
            return cookie != null ? cookie.Value : null;
        }
    }
}