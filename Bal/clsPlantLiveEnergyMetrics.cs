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
    public class clsPlantLiveEnergyMetrics
    {
        public double RealTimeDemandKW      { get; set; }
        public double TodayConsumptionKWH   { get; set; }
        public double MonthlyConsumptionMWH { get; set; }
        public double PowerFactor           { get; set; }
        public double SolarGenerationKW     { get; set; }
        public double PeakDemandKW          { get; set; }
        public double CO2Reduction          { get; set; }
        public double EnergyCost            { get; set; }

        public clsPlantLiveEnergyMetrics()
        {
            Initialization();
        }

        public void Initialization() //initialization  
        {
            try
            {
               RealTimeDemandKW = 0;
               TodayConsumptionKWH   =0;
               MonthlyConsumptionMWH =0;
               PowerFactor           =0;
               SolarGenerationKW     =0;
               PeakDemandKW          =0;
               CO2Reduction          =0;
               EnergyCost            =0;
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

        public clsPlantLiveEnergyMetrics(SqlDataReader reader)
        {
            try
            {
                RealTimeDemandKW = SqlDataReaderHelper.GetDouble(reader, "RealTimeDemandKW");
                TodayConsumptionKWH = SqlDataReaderHelper.GetDouble(reader, "TodayConsumptionKWH");
                MonthlyConsumptionMWH = SqlDataReaderHelper.GetDouble(reader, "MonthlyConsumptionMWH");
                PowerFactor = SqlDataReaderHelper.GetDouble(reader, "PowerFactor");
                SolarGenerationKW = SqlDataReaderHelper.GetDouble(reader, "SolarGenerationKW");
                PeakDemandKW = SqlDataReaderHelper.GetDouble(reader, "PeakDemandKW");
                CO2Reduction = SqlDataReaderHelper.GetDouble(reader, "CO2Reduction");
                EnergyCost = SqlDataReaderHelper.GetDouble(reader, "EnergyCost");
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

    public class clsPlantLiveEnergyMetricsCollection
    {
        public List<clsPlantLiveEnergyMetrics> lstPlantLiveEnergyMetrics = new List<clsPlantLiveEnergyMetrics>();
        public clsPlantLiveEnergyMetricsCollection(int PlantID, string EngeryType, string ReportFilterDate)
        {
            lstPlantLiveEnergyMetrics = new System.Collections.Generic.List<clsPlantLiveEnergyMetrics>();
            try
            {
                using (SqlCommand cmd = new SqlCommand("USP_GetPlantLiveEnergyMetrics"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@PlantID", PlantID);
                    cmd.Parameters.AddWithValue("@EngeryType", EngeryType);
                    cmd.Parameters.AddWithValue("@ReportFilterDate", ReportFilterDate);
                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd))
                    {
                        while (reader.Read())
                        {
                            lstPlantLiveEnergyMetrics.Add(new clsPlantLiveEnergyMetrics(reader));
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