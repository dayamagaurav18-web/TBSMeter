using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Data;
using System.Configuration;
using System.Data.SqlClient;
using System.Data.SqlTypes;
using Dal;
using System.Reflection;

namespace Bal
{
    public class clsGetChilledWaterSystemStatus
    {
        public double RealTimeDemandKW { get; set; }

        public string Parameter { get; set; }
        public string Chiller01 { get; set; }
        public string Chiller02 { get; set; }
        public string Chiller03 { get; set; }
        public string CWPumps { get; set; }
        public string CoolingTower { get; set; }


        public clsGetChilledWaterSystemStatus()
        {
            Initialization();
        }

        public void Initialization() //initialization  
        {
            try
            {
                Parameter = "";
                Chiller01 = "";
                Chiller02 = "";
                Chiller03 = "";
                CWPumps = "";
                CoolingTower = "";
            }
            catch (clsException objEx)
            {
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;  //ErrorLog.LogErrorMessage(objEx);
            }
            catch (Exception ex)
            {
                clsException objEx = new clsException(ex, TypeOfError.ApplicationError);
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;  //ErrorLog.LogErrorMessage(objEx);
            }
        }

        public clsGetChilledWaterSystemStatus(SqlDataReader reader)
        {
            try
            {
                Parameter = SqlDataReaderHelper.GetString(reader, "Parameter");
                Chiller01 = SqlDataReaderHelper.GetString(reader, "Chiller01");
                Chiller02 = SqlDataReaderHelper.GetString(reader, "Chiller02");
                Chiller03 = SqlDataReaderHelper.GetString(reader, "Chiller03");
                CWPumps = SqlDataReaderHelper.GetString(reader, "CWPumps");
                CoolingTower = SqlDataReaderHelper.GetString(reader, "CoolingTower");
            }
            catch (clsException objEx)
            {
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;  //ErrorLog.LogErrorMessage(objEx);
            }
            catch (Exception ex)
            {
                clsException objEx = new clsException(ex, TypeOfError.ApplicationError);
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;  //ErrorLog.LogErrorMessage(objEx);
            }
        }
    }

    public class clsGetChilledWaterSystemStatusCollection
    {
        public List<clsGetChilledWaterSystemStatus> lstChilledWaterSystemStatus = new List<clsGetChilledWaterSystemStatus>();
        public clsGetChilledWaterSystemStatusCollection(int Companyid)
        {
            lstChilledWaterSystemStatus = new System.Collections.Generic.List<clsGetChilledWaterSystemStatus>();
            try
            {
                using (SqlCommand cmd = new SqlCommand("GetChilledWaterSystemStatus"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@Companyid", Companyid);
                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd))
                    {
                        while (reader.Read())
                        {
                            lstChilledWaterSystemStatus.Add(new clsGetChilledWaterSystemStatus(reader));
                        }
                    }
                }
            }
            catch (clsException objEx)
            {
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;  //ErrorLog.LogErrorMessage(objEx);
            }
            catch (Exception ex)
            {
                clsException objEx = new clsException(ex, TypeOfError.ApplicationError);
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;  //ErrorLog.LogErrorMessage(objEx);
            }
        }
    }

}