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
    public class clsGetChilledWaterSystemInformation
    {
        // ---- Cooling Tower ----
        public double Total_CTFan_OK_Sum { get; set; }
        public string CoolingTowerStatus { get; set; }

        // ---- Condenser Pump ----
        public double Total_CondPump_OK_Sum { get; set; }
        public string CondPumpStatus { get; set; }

        // ---- Chillers ----
        public double Chiller_1_Sum { get; set; }
        public string Chiller_1_Status { get; set; }

        public double Chiller_2_Sum { get; set; }
        public string Chiller_2_Status { get; set; }

        public double Chiller_3_Sum { get; set; }
        public string Chiller_3_Status { get; set; }

        // ---- Primary Pump ----
        public double Total_PriPump_OK_Sum { get; set; }
        public string PriPumpStatus { get; set; }

        // ---- CWS Secondary Pump ----
        public double Total_CWSSecPump_OK_Sum { get; set; }
        public string CWSSecPumpStatus { get; set; }

        public clsGetChilledWaterSystemInformation()
        {
            Initialization();
        }

        public void Initialization() //initialization  
        {
            try
            {
                Total_CTFan_OK_Sum = 0;
                CoolingTowerStatus = "OFF";

                Total_CondPump_OK_Sum = 0;
                CondPumpStatus = "OFF";

                Chiller_1_Sum = 0;
                Chiller_1_Status = "OFF";

                Chiller_2_Sum = 0;
                Chiller_2_Status = "OFF";

                Chiller_3_Sum = 0;
                Chiller_3_Status = "OFF";

                Total_PriPump_OK_Sum = 0;
                PriPumpStatus = "OFF";

                Total_CWSSecPump_OK_Sum = 0;
                CWSSecPumpStatus = "OFF";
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

        // sp_GetRealTimeMonitoringData returns multiple result sets in this order:
        // 1) Cooling Tower  2) Condenser Pump  3) Chillers  4) Primary Pumps  5) CWS Secondary Pumps  6) Hot Water System
        // This constructor reads the first 5 result sets (Chilled Water side) in order.
        public clsGetChilledWaterSystemInformation(SqlDataReader reader)
        {
            try
            {
                // ---- Result Set 1: Cooling Tower ----
                if (reader.Read())
                {
                    Total_CTFan_OK_Sum = SqlDataReaderHelper.GetDouble(reader, "Total_CTFan_OK_Sum");
                    CoolingTowerStatus = SqlDataReaderHelper.GetString(reader, "CoolingTowerStatus");
                }

                // ---- Result Set 2: Condenser Pump ----
                if (reader.NextResult() && reader.Read())
                {
                    Total_CondPump_OK_Sum = SqlDataReaderHelper.GetDouble(reader, "Total_CondPump_OK_Sum");
                    CondPumpStatus = SqlDataReaderHelper.GetString(reader, "CondPumpStatus");
                }

                // ---- Result Set 3: Chillers 1, 2, 3 ----
                if (reader.NextResult() && reader.Read())
                {
                    Chiller_1_Sum = SqlDataReaderHelper.GetDouble(reader, "Chiller_1_Sum");
                    Chiller_1_Status = SqlDataReaderHelper.GetString(reader, "Chiller_1_Status");

                    Chiller_2_Sum = SqlDataReaderHelper.GetDouble(reader, "Chiller_2_Sum");
                    Chiller_2_Status = SqlDataReaderHelper.GetString(reader, "Chiller_2_Status");

                    Chiller_3_Sum = SqlDataReaderHelper.GetDouble(reader, "Chiller_3_Sum");
                    Chiller_3_Status = SqlDataReaderHelper.GetString(reader, "Chiller_3_Status");
                }

                // ---- Result Set 4: Primary Pumps ----
                if (reader.NextResult() && reader.Read())
                {
                    Total_PriPump_OK_Sum = SqlDataReaderHelper.GetDouble(reader, "Total_PriPump_OK_Sum");
                    PriPumpStatus = SqlDataReaderHelper.GetString(reader, "PriPumpStatus");
                }

                // ---- Result Set 5: CWS Secondary Pumps ----
                if (reader.NextResult() && reader.Read())
                {
                    Total_CWSSecPump_OK_Sum = SqlDataReaderHelper.GetDouble(reader, "Total_CWSSecPump_OK_Sum");
                    CWSSecPumpStatus = SqlDataReaderHelper.GetString(reader, "CWSSecPumpStatus");
                }

                // Result Set 6 (Hot Water System) is intentionally not consumed here —
                // that belongs to clsGetHotWaterSystemInformation.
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

    public class clsGetChilledWaterSystemInformationCollection
    {
        public List<clsGetChilledWaterSystemInformation> lstGetChilledWaterSystemInformation = new List<clsGetChilledWaterSystemInformation>();

        public clsGetChilledWaterSystemInformationCollection(string SelectedDate)
        {
            lstGetChilledWaterSystemInformation = new System.Collections.Generic.List<clsGetChilledWaterSystemInformation>();
            try
            {
                using (SqlCommand cmd = new SqlCommand("sp_GetChilledWaterSystemInformation"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@ReportDate", SelectedDate);
                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd))
                    {
                        // The SP returns one row per result set (last-record-of-day),
                        // so this yields a single combined object.
                        lstGetChilledWaterSystemInformation.Add(new clsGetChilledWaterSystemInformation(reader));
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
