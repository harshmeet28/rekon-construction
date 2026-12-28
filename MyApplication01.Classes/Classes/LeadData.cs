using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace MyApplication01.Classes
{
    public class LeadData
    {
        private static string ConnStr
        {
            get { return ConfigurationManager.ConnectionStrings["Rekcon"].ConnectionString; }
        }

        public DataSet GetLeadMarketplace(int agentUserId)
        {
            DataSet ds = new DataSet();
            using (SqlConnection con = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_GetLeadMarketplace", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@AgentUserId", SqlDbType.Int).Value = agentUserId;

                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    da.Fill(ds);
                }
            }
            return ds;
        }

        public DataTable ClaimLead(int agentUserId, int leadId)
        {
            DataTable dt = new DataTable();
            using (SqlConnection con = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_ClaimLead", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@AgentUserId", SqlDbType.Int).Value = agentUserId;
                cmd.Parameters.Add("@LeadId", SqlDbType.Int).Value = leadId;

                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    da.Fill(dt);
                }
            }
            return dt;
        }

        public DataTable GetAgentClaimedLeads(int agentUserId)
        {
            DataTable dt = new DataTable();
            using (SqlConnection con = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_GetAgentClaimedLeads", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@AgentUserId", SqlDbType.Int).Value = agentUserId;

                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    da.Fill(dt);
                }
            }
            return dt;
        }

        /// <summary>
        /// Returns rows affected, or -1 if the stored procedure uses SET NOCOUNT ON.
        /// </summary>
        public int UpdateLeadStatus(int leadId, int agentUserId, string leadStatus, string agentNotes)
        {
            using (SqlConnection con = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_UpdateLeadStatus", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@LeadId", SqlDbType.Int).Value = leadId;
                cmd.Parameters.Add("@AgentUserId", SqlDbType.Int).Value = agentUserId;
                cmd.Parameters.Add("@LeadStatus", SqlDbType.NVarChar, 25).Value = leadStatus;
                cmd.Parameters.Add("@AgentNotes", SqlDbType.NVarChar, 600).Value = agentNotes ?? string.Empty;

                con.Open();
                return cmd.ExecuteNonQuery();
            }
        }
    }
}