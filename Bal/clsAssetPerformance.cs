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
    public class clsAssetPerformance
    {
        public int ID { get; set; }
        public int FinancialYearID { get; set; }
        public string MachineName { get; set; }
        public string Department { get; set; }
        public double LiveKW { get; set; }
        public double Utilization { get; set; }
        public string HealthStatus { get; set; }
        public string MachineStatus { get; set; }
        public double TodayEnergy { get; set; }
        public double CostPerHour { get; set; }
        public double PowerFactor { get; set; }


        public clsAssetPerformance()
        {
            Initialization();
        }

        public void Initialization() //initialization
        {
            try
            {
                ID = 0;
                FinancialYearID = 0;
                MachineName = "";
                Department = "";
                LiveKW = 0;
                Utilization = 0;
                HealthStatus = "";
                MachineStatus = "";
                TodayEnergy = 0;
                CostPerHour = 0;
                PowerFactor = 0;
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

        public clsAssetPerformance(SqlDataReader reader)
        {
            try
            {
                ID = SqlDataReaderHelper.GetInt(reader, "ID");
                FinancialYearID = SqlDataReaderHelper.GetInt(reader, "FinancialYearID");
                MachineName = SqlDataReaderHelper.GetString(reader, "MachineName");
                Department = SqlDataReaderHelper.GetString(reader, "Department");
                LiveKW = SqlDataReaderHelper.GetDouble(reader, "LiveKW");
                Utilization = SqlDataReaderHelper.GetDouble(reader, "Utilization");
                HealthStatus = SqlDataReaderHelper.GetString(reader, "HealthStatus");
                MachineStatus = SqlDataReaderHelper.GetString(reader, "MachineStatus");
                TodayEnergy = SqlDataReaderHelper.GetDouble(reader, "TodayEnergy");
                CostPerHour = SqlDataReaderHelper.GetDouble(reader, "CostPerHour");
                PowerFactor = SqlDataReaderHelper.GetDouble(reader, "PowerFactor");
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

    public class clsAssetPerformanceCollection
    {
        public List<clsAssetPerformance> lstAssetPerformance = new List<clsAssetPerformance>();
        public clsAssetPerformanceCollection(int PlantID, string SelectedDate)
        {
            lstAssetPerformance = new System.Collections.Generic.List<clsAssetPerformance>();
            try
            {
                using (SqlCommand cmd = new SqlCommand("sp_GetAssetPerformance"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.CommandTimeout = 120;
                    cmd.Parameters.Add("@PlantID", SqlDbType.Int).Value = PlantID;

                    DateTime selectedDate;
                    cmd.Parameters.Add("@SelectedDate", SqlDbType.Date).Value =
                        DateTime.TryParse(SelectedDate, out selectedDate)
                            ? (object)selectedDate.Date
                            : DBNull.Value;

                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd, false))
                    {
                        while (reader.Read())
                        {
                            lstAssetPerformance.Add(new clsAssetPerformance(reader));
                        }
                    }
                }
            }
            catch (clsException objEx)
            {
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;
            }
            catch (Exception ex)
            {
                clsException objEx = new clsException(ex, TypeOfError.ApplicationError);
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;
            }
        }
    }
}
