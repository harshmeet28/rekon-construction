using System;
using System.Collections;
using System.Data;

public class AddProject : clsCommonProperty
{
    private string filename = "AddProject.cs";

    #region "Enums"
    public enum ProjectTypes
    {
        Residential = 1,
        Commercial = 2,
        Industrial = 3,
        Infrastructure = 4
    }

    public enum ProjectStatuses
    {
        Planning = 1,
        In_Progress = 2,
        On_Hold = 3,
        Completed = 4
    }
    #endregion

    #region "Properties"
    private string _ProjectName = string.Empty;
    public string ProjectName { get { return _ProjectName; } set { _ProjectName = value; } }

    private string _ClientName = string.Empty;
    public string ClientName { get { return _ClientName; } set { _ClientName = value; } }

    private string _Location = string.Empty;
    public string Location { get { return _Location; } set { _Location = value; } }

    private int _ProjectType = 0;
    public int ProjectType { get { return _ProjectType; } set { _ProjectType = value; } }

    private int _ProjectStatus = 0;
    public int ProjectStatus { get { return _ProjectStatus; } set { _ProjectStatus = value; } }

    private decimal _EstimatedBudget = 0;
    public decimal EstimatedBudget { get { return _EstimatedBudget; } set { _EstimatedBudget = value; } }

    private DateTime _StartDate = DateTime.UtcNow;
    public DateTime StartDate { get { return _StartDate; } set { _StartDate = value; } }

    private string _Description = string.Empty;
    public string Description { get { return _Description; } set { _Description = value; } }

    private string _SiteImage = string.Empty;
    public string SiteImage { get { return _SiteImage; } set { _SiteImage = value; } }

    private string _CreatedByName = string.Empty;
    public string CreatedByName { get { return _CreatedByName; } set { _CreatedByName = value; } }

    private Int64 _UpdatedBy = 0;
    public Int64 UpdatedBy { get { return _UpdatedBy; } set { _UpdatedBy = value; } }

    private string _UpdatedByName = string.Empty;
    public string UpdatedByName { get { return _UpdatedByName; } set { _UpdatedByName = value; } }

    private string _FilterStartDate = string.Empty;
    public string FilterStartDate { get { return _FilterStartDate; } set { _FilterStartDate = value; } }

    private string _FilterEndDate = string.Empty;
    public string FilterEndDate { get { return _FilterEndDate; } set { _FilterEndDate = value; } }
    #endregion

    #region "Add Delete Update Methods"
    public bool Add()
    {
        try
        {
            DataRecieved = false;
            clsData obj = new clsData();
            Hashtable HT = SetObject();
            string ResultId = obj.ExecuteProcedureGetReturnValue("sp_Projects_AddNew", HT);
            if (!string.IsNullOrEmpty(ResultId) && ResultId != "0")
            {
                Id = Convert.ToInt64(ResultId);
                DataRecieved = true;
            }
        }
        catch (Exception ex)
        {
            DataRecieved = false;
            new ClsException(filename, "Add", ex);
        }
        return DataRecieved;
    }

    public bool Update()
    {
        try
        {
            DataRecieved = false;
            clsData obj = new clsData();
            Hashtable HT = SetObject();
            HT.Add("Id", Id);
            string ResultId = obj.ExecuteProcedureGetReturnValue("sp_Projects_Update", HT);
            if (!string.IsNullOrEmpty(ResultId) && ResultId != "0")
            {
                Id = Convert.ToInt64(ResultId);
                DataRecieved = true;
            }
        }
        catch (Exception ex)
        {
            DataRecieved = false;
            new ClsException(filename, "Update", ex);
        }
        return DataRecieved;
    }

    public bool Delete()
    {
        try
        {
            DataRecieved = false;
            clsData obj = new clsData();
            Hashtable HT = new Hashtable();
            HT.Add("Id", Id);
            HT.Add("UpdatedBy", UpdatedBy);
            HT.Add("UpdatedByName", UpdatedByName);
            string ResultId = obj.ExecuteProcedureGetReturnValue("sp_Projects_Delete", HT);
            if (!string.IsNullOrEmpty(ResultId) && ResultId != "0")
            {
                Id = Convert.ToInt64(ResultId);
                DataRecieved = true;
            }
        }
        catch (Exception ex)
        {
            DataRecieved = false;
            new ClsException(filename, "Delete", ex);
        }
        return DataRecieved;
    }

    public Hashtable SetObject()
    {
        Hashtable HT = new Hashtable();
        HT.Add("ProjectName", ProjectName);
        HT.Add("ClientName", ClientName);
        HT.Add("Location", Location);
        HT.Add("ProjectType", ProjectType);
        HT.Add("ProjectStatus", ProjectStatus);
        HT.Add("EstimatedBudget", EstimatedBudget);
        HT.Add("StartDate", StartDate);
        HT.Add("Description", Description);
        HT.Add("SiteImage", SiteImage);
        HT.Add("CreatedBy", CreatedBy);
        HT.Add("CreatedByName", CreatedByName);
        HT.Add("CreatedDate", CreatedDate);
        HT.Add("UpdatedBy", UpdatedBy);
        HT.Add("UpdatedByName", UpdatedByName);
        HT.Add("UpdatedDate", UpdatedDate);
        HT.Add("IsActive", IsActive);
        HT.Add("IsDeleted", IsDeleted);
        HT.Add("IsApprovedByAdmin", IsApprovedByAdmin);
        return HT;
    }
    #endregion

    #region "Get Methods"
    public DataTable GetList()
    {
        DataTable dt = new DataTable();
        try
        {
            clsData obj = new clsData();
            Hashtable HT = new Hashtable();
            HT.Add("Id", Id);
            HT.Add("ProjectName", ProjectName);
            HT.Add("ProjectType", ProjectType);
            HT.Add("ProjectStatus", ProjectStatus);
            HT.Add("Take", Take);
            HT.Add("Skip", Skip);
            HT.Add("CheckDelete", CheckDelete);
            HT.Add("CheckActive", CheckActive);
            HT.Add("CheckApprovedByAdmin", CheckApprovedByadmin);
            HT.Add("StartDate", FilterStartDate);
            HT.Add("EndDate", FilterEndDate);
            dt = obj.GetDataFromStoredProcedure("sp_Projects_Get", HT);
        }
        catch (Exception ex)
        {
            DataRecieved = false;
            new ClsException(filename, "GetList", ex);
        }
        return dt;
    }

    public bool GetRecord()
    {
        DataTable dt = new DataTable();
        DataRecieved = false;
        try
        {
            clsData obj = new clsData();
            Hashtable HT = new Hashtable();
            HT.Add("Id", Id);
            HT.Add("ProjectName", ProjectName);
            HT.Add("ProjectType", ProjectType);
            HT.Add("ProjectStatus", ProjectStatus);
            HT.Add("Take", 1);
            HT.Add("Skip", Skip);
            HT.Add("CheckDelete", CheckDelete);
            HT.Add("CheckActive", CheckActive);
            HT.Add("CheckApprovedByAdmin", CheckApprovedByadmin);
            HT.Add("StartDate", FilterStartDate);
            HT.Add("EndDate", FilterEndDate);

            dt = obj.GetDataFromStoredProcedure("sp_Projects_Get", HT);
            if (dt != null && dt.Rows.Count > 0)
            {
                Id = Convert.ToInt64(dt.Rows[0]["Id"].ToString());
                ProjectName = Convert.ToString(dt.Rows[0]["ProjectName"].ToString());
                ClientName = Convert.ToString(dt.Rows[0]["ClientName"].ToString());
                Location = Convert.ToString(dt.Rows[0]["Location"].ToString());
                ProjectType = Convert.ToInt32(dt.Rows[0]["ProjectType"].ToString());
                ProjectStatus = Convert.ToInt32(dt.Rows[0]["ProjectStatus"].ToString());
                EstimatedBudget = Convert.ToDecimal(dt.Rows[0]["EstimatedBudget"].ToString());
                if (!string.IsNullOrEmpty(dt.Rows[0]["StartDate"].ToString()))
                {
                    StartDate = Convert.ToDateTime(dt.Rows[0]["StartDate"].ToString());
                }
                Description = Convert.ToString(dt.Rows[0]["Description"].ToString());
                SiteImage = Convert.ToString(dt.Rows[0]["SiteImage"].ToString());
                IsActive = Convert.ToBoolean(dt.Rows[0]["IsActive"].ToString());
                IsDeleted = Convert.ToBoolean(dt.Rows[0]["IsDeleted"].ToString());
                IsApprovedByAdmin = Convert.ToBoolean(dt.Rows[0]["IsApprovedByAdmin"].ToString());
                CreatedBy = Convert.ToInt64(dt.Rows[0]["CreatedBy"].ToString());
                CreatedByName = Convert.ToString(dt.Rows[0]["CreatedByName"].ToString());
                CreatedDate = Convert.ToDateTime(dt.Rows[0]["CreatedDate"].ToString());
                DataRecieved = true;
            }
        }
        catch (Exception ex)
        {
            DataRecieved = false;
            new ClsException(filename, "GetRecord", ex);
        }
        return DataRecieved;
    }

    public Int64 TotalDataCount(AddProject item)
    {
        Int64 data = 0;
        try
        {
            clsData obj = new clsData();
            string str = "SELECT COUNT(Id) FROM Projects WITH(NOLOCK) WHERE ";
            str += (item.CheckDelete != 2) ? ("IsDeleted = " + item.CheckDelete) : "IsDeleted = 0";

            if (item.CheckActive != 2)
                str += " AND IsActive = " + item.CheckActive;
            if (item.ProjectType != 0)
                str += " AND ProjectType = " + item.ProjectType;
            if (item.ProjectStatus != 0)
                str += " AND ProjectStatus = " + item.ProjectStatus;
            if (!string.IsNullOrEmpty(item.ProjectName))
                str += " AND ProjectName LIKE '%" + item.ProjectName.Replace("'", "''") + "%'";

            string Result = obj.GetScalarValueWithValue(str);
            if (!string.IsNullOrEmpty(Result) && Result != "0")
            {
                data = Convert.ToInt64(Result);
            }
        }
        catch (Exception ex)
        {
            new ClsException(filename, "TotalDataCount", ex);
        }
        return data;
    }
    #endregion
}