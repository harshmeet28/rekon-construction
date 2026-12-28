using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

public class ClsException
{
    public ClsException() { }
    public ClsException(string pageName,string methodName,Exception ex)
    {
        try
        {
            clsData obj = new clsData();
            Hashtable HT = new Hashtable();
            HT.Add("PageName", pageName);
            HT.Add("MethodName", methodName);
            HT.Add("Exception", ex.Message);
            HT.Add("CreatedDate", DateTime.UtcNow);
            HT.Add("IpAddress", obj.GetUserIP());
            HT.Add("LineNumber", obj.GetLineNumber(ex));
            obj.ExecuteProcedureGetReturnValue("sp_Error_AddNew", HT);
        }
        catch (Exception)
        {

        }
    }

}
