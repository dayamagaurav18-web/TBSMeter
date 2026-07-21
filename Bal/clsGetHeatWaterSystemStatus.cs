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
    public  class clsGetHeatWaterSystemStatus
   {
       public string Parameter { get; set; }
       public string HeatPump01 { get; set; }
       public string HeatPump02 { get; set; }
       public string HeatPump03 { get; set; }
      

        public clsGetHeatWaterSystemStatus()
        {
            Initialization();
        }

        public void Initialization() //initialization  
        {
            try
            {
                Parameter = "";
                HeatPump01 = "";
                HeatPump02 = "";
                HeatPump03 = "";
              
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

        public clsGetHeatWaterSystemStatus(SqlDataReader reader)
        {
            try
            {
                Parameter = SqlDataReaderHelper.GetString(reader, "Parameter");
                HeatPump01 = SqlDataReaderHelper.GetString(reader, "HeatPump01");
                HeatPump02 = SqlDataReaderHelper.GetString(reader, "HeatPump02");
                HeatPump03 = SqlDataReaderHelper.GetString(reader, "HeatPump03");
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

    public class clsGetHeatWaterSystemStatusCollection
    {
        public List<clsGetHeatWaterSystemStatus> lstHeatWaterSystemStatus = new List<clsGetHeatWaterSystemStatus>();
        public clsGetHeatWaterSystemStatusCollection(int Companyid)
        {
            lstHeatWaterSystemStatus = new System.Collections.Generic.List<clsGetHeatWaterSystemStatus>();
            try
            {
                using (SqlCommand cmd = new SqlCommand("GetHeatWaterSystemStatus"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@Companyid", Companyid);
                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd))
                    {
                        while (reader.Read())
                        {
                            lstHeatWaterSystemStatus.Add(new clsGetHeatWaterSystemStatus(reader));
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