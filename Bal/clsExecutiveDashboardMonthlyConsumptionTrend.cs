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
    public class clsExecutiveDashboardMonthlyConsumptionTrend
    {
        public string MonthName { get; set; }
        public double GridValue { get; set; }
        public double PreviousGridValue { get; set; }


        public clsExecutiveDashboardMonthlyConsumptionTrend()
        {
            Initialization();
        }

        public void Initialization() //initialization  
        {
            try
            {
                MonthName = "";
                GridValue = 0;
                PreviousGridValue = 0;
           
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

        public clsExecutiveDashboardMonthlyConsumptionTrend(SqlDataReader reader)
        {
            try
            {
                MonthName = SqlDataReaderHelper.GetString(reader, "MonthName");
                GridValue = SqlDataReaderHelper.GetDouble(reader, "GridValue");
                PreviousGridValue = SqlDataReaderHelper.GetDouble(reader, "PreviousGridValue");
              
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

    public class clsExecutiveDashboardMonthlyConsumptionTrendCollection
    {
        public List<clsExecutiveDashboardMonthlyConsumptionTrend> lstExecutiveDashboardMonthlyConsumptionTrend = new List<clsExecutiveDashboardMonthlyConsumptionTrend>();
        public clsExecutiveDashboardMonthlyConsumptionTrendCollection(string FromDate, string ToDate, string Mode)
        {
            lstExecutiveDashboardMonthlyConsumptionTrend = new System.Collections.Generic.List<clsExecutiveDashboardMonthlyConsumptionTrend>();
            try
            {
                DateTime fromDate;
                DateTime toDate;

                if (!DateTime.TryParseExact(FromDate, "yyyy-MM-dd", System.Globalization.CultureInfo.InvariantCulture,
                    System.Globalization.DateTimeStyles.None, out fromDate) ||
                    !DateTime.TryParseExact(ToDate, "yyyy-MM-dd", System.Globalization.CultureInfo.InvariantCulture,
                    System.Globalization.DateTimeStyles.None, out toDate) ||
                    fromDate > toDate)
                {
                    return;
                }

                using (SqlCommand cmd = new SqlCommand("sp_GetMonthlyConsumptionTrend"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.CommandTimeout = 120;
                    cmd.Parameters.Add("@FromDate", SqlDbType.Date).Value = fromDate.Date;
                    cmd.Parameters.Add("@ToDate", SqlDbType.Date).Value = toDate.Date;
                    cmd.Parameters.Add("@Mode", SqlDbType.NVarChar, 10).Value =
                        Mode == "6M" || Mode == "YoY" ? Mode : "12M";
                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd))
                    {
                        while (reader.Read())
                        {
                            lstExecutiveDashboardMonthlyConsumptionTrend.Add(new clsExecutiveDashboardMonthlyConsumptionTrend(reader));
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