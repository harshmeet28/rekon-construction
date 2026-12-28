using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

public class clsCommonProperty
{
    private Int64 _Id=0;
    public Int64 Id
    {
        get { return _Id; }
        set { _Id = value; }
    }
    private Int64 _CreatedBy = 0;
    public Int64 CreatedBy
    {
        get { return _CreatedBy; }
        set { _CreatedBy = value; }
    }
    private int _Take = 0;
    public int Take
    {
        get { return _Take; }
        set { _Take = value; }
    }
    private int _Skip = 0;
    public int Skip
    {
        get { return _Skip; }
        set { _Skip = value; }
    }
    private DateTime _CreatedDate = DateTime.UtcNow;
    public DateTime CreatedDate { get { return _CreatedDate; } set { _CreatedDate = value; } }
    private DateTime _UpdatedDate = DateTime.UtcNow;
    public DateTime UpdatedDate { get { return _UpdatedDate; } set { _UpdatedDate = value; } }
    private int _CheckDelete = (int)clsData.BooleanValue.Both;
    public int CheckDelete { get { return _CheckDelete; } set { _CheckDelete = value; } }

    private int _CheckActive = (int)clsData.BooleanValue.Both;
    public int CheckActive { get { return _CheckActive; } set { _CheckActive = value; } }

    private int _CheckApprovedByadmin = (int)clsData.BooleanValue.Both;
    public int CheckApprovedByadmin { get { return _CheckApprovedByadmin; } set { _CheckApprovedByadmin = value; } }

    private bool _IsDeleted = false;
    public bool IsDeleted { get { return _IsDeleted; } set { _IsDeleted = value; } }

    private bool _IsApprovedByAdmin = false;
    public bool IsApprovedByAdmin { get { return _IsApprovedByAdmin; } set { _IsApprovedByAdmin = value; } }

    private bool _IsActive = false;
    public bool IsActive { get { return _IsActive; } set { _IsActive = value; } }

    private bool _DataRecieved = false;
    public bool DataRecieved { get { return _DataRecieved; } set { _DataRecieved = value; } }
}
