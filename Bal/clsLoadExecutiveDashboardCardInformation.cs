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
    public class clsLoadExecutiveDashboardCardInformation
    {
        public double TodayEnergy { get; set; }
        public double MonthlyEnergy { get; set; }
        public double QuarterlyEnergy { get; set; }
        public double YearlyEnergy { get; set; }
        public double TodayPF { get; set; }
        public double TodayDemand { get; set; }
        public double MonthlyPF { get; set; }
        public double MonthlyDemand { get; set; }
        public double QuarterlyPF { get; set; }
        public double QuarterlyDemand { get; set; }
        public double YearlyPF { get; set; }
        public double YearlyDemand { get; set; }
        public double TodayConsumptionFactor { get; set; }
        public double MonthlyConsumptionFactor { get; set; }
        public double QuarterlyConsumptionFactor { get; set; }
        public double YearlyConsumptionFactor { get; set; }


        public clsLoadExecutiveDashboardCardInformation()
        {
            Initialization();
        }

        public void Initialization() //initialization  
        {
            try
            {
             TodayEnergy     =0;
             MonthlyEnergy   =0;
             QuarterlyEnergy =0;
             YearlyEnergy = 0;
             TodayPF = 0;
             TodayDemand = 0;
             MonthlyPF = 0;
             MonthlyDemand = 0;
             QuarterlyPF = 0;
             QuarterlyDemand = 0;
             YearlyPF = 0;
             YearlyDemand = 0;
             TodayConsumptionFactor = 0;
             MonthlyConsumptionFactor = 0;
             QuarterlyConsumptionFactor = 0;
             YearlyConsumptionFactor = 0;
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

        public clsLoadExecutiveDashboardCardInformation(SqlDataReader reader)
        {
            try
            {
                TodayEnergy = SqlDataReaderHelper.GetDouble(reader, "TodayEnergy");
                MonthlyEnergy = SqlDataReaderHelper.GetDouble(reader, "MonthlyEnergy");
                QuarterlyEnergy = SqlDataReaderHelper.GetDouble(reader, "QuarterlyEnergy");
                YearlyEnergy = SqlDataReaderHelper.GetDouble(reader, "YearlyEnergy");
                TodayPF = SqlDataReaderHelper.GetDouble(reader, "TodayPF");
                TodayDemand = SqlDataReaderHelper.GetDouble(reader, "TodayDemand");
                MonthlyPF = SqlDataReaderHelper.GetDouble(reader, "MonthlyPF");
                MonthlyDemand = SqlDataReaderHelper.GetDouble(reader, "MonthlyDemand");
                QuarterlyPF = SqlDataReaderHelper.GetDouble(reader, "QuarterlyPF");
                QuarterlyDemand = SqlDataReaderHelper.GetDouble(reader, "QuarterlyDemand");
                YearlyPF = SqlDataReaderHelper.GetDouble(reader, "YearlyPF");
                YearlyDemand = SqlDataReaderHelper.GetDouble(reader, "YearlyDemand");
                TodayConsumptionFactor = SqlDataReaderHelper.GetDouble(reader, "TodayConsumptionFactor");
                MonthlyConsumptionFactor = SqlDataReaderHelper.GetDouble(reader, "MonthlyConsumptionFactor");
                QuarterlyConsumptionFactor = SqlDataReaderHelper.GetDouble(reader, "QuarterlyConsumptionFactor");
                YearlyConsumptionFactor = SqlDataReaderHelper.GetDouble(reader, "YearlyConsumptionFactor");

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

    public class clsLoadExecutiveDashboardCardInformationCollection
    {
        public List<clsLoadExecutiveDashboardCardInformation> lstLoadExecutiveDashboardCardInformation = new List<clsLoadExecutiveDashboardCardInformation>();
        public clsLoadExecutiveDashboardCardInformationCollection(int PlantID, string EngeryType, string ReportFilterDate)
        {
            lstLoadExecutiveDashboardCardInformation = new System.Collections.Generic.List<clsLoadExecutiveDashboardCardInformation>();
            try
            {
                using (SqlCommand cmd = new SqlCommand("sp_GetExecutiveDashboardCardInformation"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@PlantID", SqlDbType.Int).Value = PlantID;
                    cmd.Parameters.Add("@EngeryType", SqlDbType.NVarChar, 50).Value = (object)EngeryType ?? DBNull.Value;

                    DateTime reportFilterDate;
                    cmd.Parameters.Add("@ReportFilterDate", SqlDbType.Date).Value =
                        DateTime.TryParse(ReportFilterDate, out reportFilterDate)
                            ? (object)reportFilterDate.Date
                            : DBNull.Value;
                    
                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd, false))
                    {
                        while (reader.Read())
                        {
                            lstLoadExecutiveDashboardCardInformation.Add(new clsLoadExecutiveDashboardCardInformation(reader));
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