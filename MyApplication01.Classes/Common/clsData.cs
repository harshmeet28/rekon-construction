using System;
using System.IO;
using System.Data;
using System.Data.SqlClient;
using System.Collections;
using System.Collections.Generic;
using System.Configuration;
using System.Globalization;
using System.Linq;
using System.Net;
using System.Text;
using System.Threading.Tasks;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using System.Web;
using System.Web.UI;


public class clsData
{
    #region "Enum"
    public enum BooleanValue
    {
        Both = 2,
        Enable = 1,
        Disable = 0
    }
    #endregion
    private SqlConnection con = new SqlConnection();
    private SqlDataAdapter adp = new SqlDataAdapter();
    private SqlCommand cmd = new SqlCommand();

    public static string DefaultOtp = "586858";

    public clsData()
    {
        con = new SqlConnection();
        con.ConnectionString = ConfigurationManager.ConnectionStrings["Rekcon"].ToString();
    }

    public void Open_Conn()
    {
        if (con.State != ConnectionState.Open)
        {
            con.Open();
        }
    }

    public void Close_Conn()
    {
        if (con.State != ConnectionState.Closed)
        {
            con.Close();
        }
    }

    // This function will be called inside Add(), Update(), and Delete() it captures SQL RETURN value SCOPE_IDENTITY() or @Id... ExecuteNonQuery return the no of rws affected 0 means operation failed
    public string ExecuteProcedureGetReturnValue(string Procedure,Hashtable HT)
    {
        string result = "0";
        con = new SqlConnection(ConfigurationManager.ConnectionStrings["Rekcon"].ToString());
        cmd = new SqlCommand(Procedure,con);
        cmd.CommandType = CommandType.StoredProcedure;
        try
        {
            foreach(string key in HT.Keys)
            {
                cmd.Parameters.AddWithValue("@" + key, HT[key] ?? DBNull.Value);
            }

            SqlParameter retval = new SqlParameter("@OUTPUT", SqlDbType.VarChar,200);
            retval.Direction = ParameterDirection.ReturnValue;
            cmd.Parameters.Add(retval);

            con.Open();
            cmd.ExecuteNonQuery();
            result = retval.Value != null ? retval.Value.ToString() : "0";
        }
        catch (Exception)
        {
            result = "0";
        }
        finally
        {
            con.Close();
            cmd.Dispose();
        }
        return result;

    }

    public DataTable GetDataFromStoredProcedure(string Procedure,Hashtable HT)
    {
        DataSet ds = new DataSet();
        cmd = new SqlCommand(Procedure, con);
        cmd.CommandType = CommandType.StoredProcedure;
        adp = new SqlDataAdapter(cmd);

        try
        {
            Open_Conn();
            foreach(string key in HT.Keys)
            {
                cmd.Parameters.AddWithValue("@" + key, HT[key] ?? DBNull.Value);
            }
            adp.Fill(ds, Procedure);
        }
        catch (Exception)
        {

        }
        finally
        {
            Close_Conn();
            cmd.Dispose();
        }
        return ds.Tables.Count > 0 ? ds.Tables[0] : new DataTable();
    }

    // This value will be used in TotalDataCount() which returns a single COUNT(*) , scalar value (first column of the first row) using ExecuteScalar
    public string GetScalarValueWithValue(string strQuery)
    {
        string vReturnValue = "";
        cmd = new SqlCommand(strQuery, con);
        try
        {
            Open_Conn();
            object val = cmd.ExecuteScalar();
            vReturnValue = val != null ? val.ToString() : "";
        }
        catch (Exception)
        {
        }
        finally
        {
            Close_Conn();
            cmd.Dispose();
        }
        return vReturnValue;
    }

    public DataTable GetDataTable(string Query)
    {
        DataSet ds = new DataSet();
        try
        {
            Open_Conn();
            adp = new SqlDataAdapter(Query, con);
            adp.Fill(ds);
        }
        catch (Exception)
        {
        }
        finally
        {
            Close_Conn();
        }
        return ds.Tables.Count > 0 ? ds.Tables[0] : new DataTable();
    }

    public string GetUserIP()
    {
        try
        {
            if (HttpContext.Current != null)
            {
                return HttpContext.Current.Request.ServerVariables["HTTP_X_FORWARDED_FOR"]
                       ?? HttpContext.Current.Request.UserHostAddress
                       ?? "";
            }
        }
        catch (Exception) { }
        return "";
    }

    public int GetLineNumber(Exception ex)
    {
        int lineNumber = 0;
        const string lineSearch = ":line ";
        int index = ex.StackTrace != null ? ex.StackTrace.LastIndexOf(lineSearch) : -1;
        if (index != -1)
        {
            string lineNumberText = ex.StackTrace.Substring(index + lineSearch.Length);
            int.TryParse(lineNumberText, out lineNumber);
        }
        return lineNumber;
    }
}

