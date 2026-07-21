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
    public class clsGetHotWaterSystemInformation
    {
        public double ChilledWaterValue { get; set; }
        public double WattsHeatPump1value { get; set; }
        public double WattsHeatPump2value { get; set; }
        public double WattsHWSSECPUMPBlk1value { get; set; }
        public double WattsHWSSECPUMPBlk2value { get; set; }
        public double WattsHWSPumpsvalue { get; set; }





        public clsGetHotWaterSystemInformation()
        {
            Initialization();
        }

        public void Initialization() //initialization  
        {
            try
            {
                ChilledWaterValue = 0;
                WattsHeatPump1value = 0;
                WattsHeatPump2value = 0;
                WattsHWSSECPUMPBlk1value = 0;
                WattsHWSSECPUMPBlk2value = 0;
                WattsHWSPumpsvalue = 0;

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

        public clsGetHotWaterSystemInformation(SqlDataReader reader)
        {
            try
            {
                ChilledWaterValue = SqlDataReaderHelper.GetDouble(reader, "ChilledWaterValue");
                WattsHeatPump1value = SqlDataReaderHelper.GetDouble(reader, "WattsHeatPump1value");
                WattsHeatPump2value = SqlDataReaderHelper.GetDouble(reader, "WattsHeatPump2value");
                WattsHWSSECPUMPBlk1value = SqlDataReaderHelper.GetDouble(reader, "WattsHWSSECPUMPBlk1value");
                WattsHWSSECPUMPBlk2value = SqlDataReaderHelper.GetDouble(reader, "WattsHWSSECPUMPBlk2value");
                WattsHWSPumpsvalue = SqlDataReaderHelper.GetDouble(reader, "WattsHWSPumpsvalue");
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

    public class clsGetHotWaterSystemInformationCollection
    {
        public List<clsGetHotWaterSystemInformation> lstGetHotWaterSystemInformation = new List<clsGetHotWaterSystemInformation>();
        public clsGetHotWaterSystemInformationCollection(string SelectedDate)
        {
            lstGetHotWaterSystemInformation = new System.Collections.Generic.List<clsGetHotWaterSystemInformation>();
            try
            {
                using (SqlCommand cmd = new SqlCommand("sp_GetHotWaterSystemInformation"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@SelectedDate", SelectedDate);
                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd))
                    {
                        while (reader.Read())
                        {
                            lstGetHotWaterSystemInformation.Add(new clsGetHotWaterSystemInformation(reader));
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