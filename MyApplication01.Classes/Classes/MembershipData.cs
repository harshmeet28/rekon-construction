using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace MyApplication01.Classes
{
    public class MembershipData
    {
        private static string ConnStr
        {
            get { return ConfigurationManager.ConnectionStrings["Rekcon"].ConnectionString; }
        }

        public DataSet GetPlansAndSubscription(int agentUserId)
        {
            DataSet ds = new DataSet();
            using (SqlConnection con = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_GetMembershipPlansAndSub", con))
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

        public void ToggleAutoRenew(int agentUserId, bool autoRenew)
        {
            using (SqlConnection con = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_ToggleAgentAutoRenew", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@AgentUserId", SqlDbType.Int).Value = agentUserId;
                cmd.Parameters.Add("@AutoRenew", SqlDbType.Bit).Value = autoRenew;

                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        public int ProcessAutoRenewal(int agentUserId, bool forceDemoSimulate)
        {
            using (SqlConnection con = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_ProcessAgentAutoRenewal", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@AgentUserId", SqlDbType.Int).Value = agentUserId;
                cmd.Parameters.Add("@ForceDemoSimulate", SqlDbType.Bit).Value = forceDemoSimulate;

                con.Open();
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (r.Read() && r["InvoiceId"] != DBNull.Value)
                        return Convert.ToInt32(r["InvoiceId"]);
                }
            }
            return 0;
        }
    }
}