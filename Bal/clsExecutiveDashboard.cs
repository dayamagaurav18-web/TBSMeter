using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Reflection;
using Dal;

namespace Bal
{
    public class clsExecutiveDashboard
    {
        /* =========================================
           SUMMARY
        ========================================= */

        public decimal TodayEnergy { get; set; }

        public decimal TodayKVAH { get; set; }

        public decimal MonthlyEnergy { get; set; }

        public decimal MonthlyKVAH { get; set; }

        public decimal QuarterlyEnergy { get; set; }

        public decimal QuarterlyKVAH { get; set; }

        public decimal PowerFactor { get; set; }

        public decimal PeakDemand { get; set; }


        /* =========================================
           ESG
        ========================================= */

        public decimal CarbonReduction { get; set; }

        public decimal RenewableShare { get; set; }

        public string ESGRating { get; set; }


        /* =========================================
           LISTS
        ========================================= */

        public List<clsMonthlyTrend> lstMonthlyTrend { get; set; }

        public List<clsDepartmentConsumption> lstDepartmentConsumption { get; set; }

        public List<clsMachinePerformance> lstMachinePerformance { get; set; }

        public List<clsPowerQuality> lstPowerQuality { get; set; }

        public List<clsEnergyLoadCurve> lstEnergyLoadCurve { get; set; }


        /* =========================================
           CONSTRUCTOR
        ========================================= */

        public clsExecutiveDashboard()
        {
            lstMonthlyTrend =
                new List<clsMonthlyTrend>();

            lstDepartmentConsumption =
                new List<clsDepartmentConsumption>();

            lstMachinePerformance =
                new List<clsMachinePerformance>();

            lstPowerQuality =
                new List<clsPowerQuality>();

            lstEnergyLoadCurve =
                new List<clsEnergyLoadCurve>();
        }


        /* =========================================
           MAIN LOAD
        ========================================= */

        public clsExecutiveDashboard(int PlantID, string EngeryType)
        {
            try
            {
                lstMonthlyTrend =
                    new List<clsMonthlyTrend>();

                lstDepartmentConsumption =
                    new List<clsDepartmentConsumption>();

                lstMachinePerformance =
                    new List<clsMachinePerformance>();

                lstPowerQuality =
                    new List<clsPowerQuality>();

                lstEnergyLoadCurve =
                    new List<clsEnergyLoadCurve>();


                using (SqlCommand cmd =
                    new SqlCommand("sp_GetExecutiveDashboard"))
                {
                    cmd.CommandType =
                        CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue(
                        "@PlantID",
                        PlantID);

                    cmd.Parameters.AddWithValue(
                      "@EngeryType",
                      EngeryType);


                    using (SqlDataReader reader =
                        clsDAL.GetDataReader(cmd))
                    {

                        /* =========================================
                           1. SUMMARY
                        ========================================= */

                        if (reader.Read())
                        {
                            TodayEnergy =
                                Convert.ToDecimal(
                                    reader["TodayEnergy"]);

                            TodayKVAH =
                                Convert.ToDecimal(
                                    reader["TodayKVAH"]);

                            MonthlyEnergy =
                                Convert.ToDecimal(
                                    reader["MonthlyEnergy"]);

                            MonthlyKVAH =
                                Convert.ToDecimal(
                                    reader["MonthlyKVAH"]);

                            QuarterlyEnergy =
                                Convert.ToDecimal(
                                    reader["QuarterlyEnergy"]);

                            QuarterlyKVAH =
                                Convert.ToDecimal(
                                    reader["QuarterlyKVAH"]);

                            PowerFactor =
                                Convert.ToDecimal(
                                    reader["PowerFactor"]);

                            PeakDemand =
                                Convert.ToDecimal(
                                    reader["PeakDemand"]);
                        }


                        /* =========================================
                           2. MONTHLY TREND
                        ========================================= */

                        if (reader.NextResult())
                        {
                            while (reader.Read())
                            {
                                clsMonthlyTrend obj =
                                    new clsMonthlyTrend();

                                obj.MonthName =
                                    reader["MonthName"]
                                    .ToString();

                                obj.GridValue =
                                    Convert.ToDecimal(
                                        reader["GridValue"]);

                                obj.SolarValue =
                                    Convert.ToDecimal(
                                        reader["SolarValue"]);

                                obj.DGValue =
                                    Convert.ToDecimal(
                                        reader["DGValue"]);

                                lstMonthlyTrend.Add(obj);
                            }
                        }


                        /* =========================================
                           3. DEPARTMENT CONSUMPTION
                        ========================================= */

                        if (reader.NextResult())
                        {
                            while (reader.Read())
                            {
                                clsDepartmentConsumption obj =
                                    new clsDepartmentConsumption();

                                obj.DepartmentName =
                                    reader["DepartmentName"]
                                    .ToString();

                                obj.EnergyValue =
                                    Convert.ToDecimal(
                                        reader["EnergyValue"]);

                                obj.KVAHValue =
                                    Convert.ToDecimal(
                                        reader["KVAHValue"]);

                                lstDepartmentConsumption.Add(obj);
                            }
                        }


                        /* =========================================
                           4. MACHINE PERFORMANCE
                        ========================================= */

                        if (reader.NextResult())
                        {
                            while (reader.Read())
                            {
                                clsMachinePerformance obj =
                                    new clsMachinePerformance();

                                obj.MachineName =
                                    reader["MachineName"]
                                    .ToString();

                                obj.Department =
                                    reader["Department"]
                                    .ToString();

                                obj.LiveKW =
                                    Convert.ToDecimal(
                                        reader["LiveKW"]);

                                obj.Utilization =
                                    Convert.ToDecimal(
                                        reader["Utilization"]);

                                obj.HealthStatus =
                                    reader["HealthStatus"]
                                    .ToString();

                                obj.MachineStatus =
                                    reader["MachineStatus"]
                                    .ToString();

                                obj.TodayEnergy =
                                    Convert.ToDecimal(
                                        reader["TodayEnergy"]);

                                obj.CostPerHour =
                                    Convert.ToDecimal(
                                        reader["CostPerHour"]);

                                obj.PowerFactor =
                               Convert.ToDecimal(
                                   reader["PowerFactor"]);

                                lstMachinePerformance.Add(obj);
                            }
                        }


                        /* =========================================
                           5. POWER QUALITY
                        ========================================= */

                        if (reader.NextResult())
                        {
                            while (reader.Read())
                            {
                                clsPowerQuality obj =
                                    new clsPowerQuality();

                                obj.Voltage =
                                    Convert.ToDecimal(
                                        reader["Voltage"]);

                                obj.CurrentValue =
                                    Convert.ToDecimal(
                                        reader["CurrentValue"]);

                                obj.FrequencyValue =
                                    Convert.ToDecimal(
                                        reader["FrequencyValue"]);

                                obj.PowerFactor =
                                    Convert.ToDecimal(
                                        reader["PowerFactor"]);

                                obj.ActivePower =
                                    Convert.ToDecimal(
                                        reader["ActivePower"]);

                                obj.ReactivePower =
                                    Convert.ToDecimal(
                                        reader["ReactivePower"]);

                                obj.ApparentPower =
                                    Convert.ToDecimal(
                                        reader["ApparentPower"]);

                                lstPowerQuality.Add(obj);
                            }
                        }


                        /* =========================================
                           6. LOAD CURVE
                        ========================================= */

                        if (reader.NextResult())
                        {
                            while (reader.Read())
                            {
                                clsEnergyLoadCurve obj =
                                    new clsEnergyLoadCurve();

                                obj.TimeLabel =
                                    reader["TimeLabel"]
                                    .ToString();

                                obj.DemandKW =
                                    Convert.ToDecimal(
                                        reader["DemandKW"]);

                                lstEnergyLoadCurve.Add(obj);
                            }
                        }


                        /* =========================================
                           7. ESG DASHBOARD
                        ========================================= */

                        if (reader.NextResult())
                        {
                            if (reader.Read())
                            {
                                CarbonReduction =
                                    Convert.ToDecimal(
                                        reader["CarbonReduction"]);

                                RenewableShare =
                                    Convert.ToDecimal(
                                        reader["RenewableShare"]);

                                ESGRating =
                                    reader["ESGRating"]
                                    .ToString();
                            }
                        }

                    }
                }
            }
            catch (clsException objEx)
            {
                objEx.ErrorPath += "\\" +
                    MethodBase.GetCurrentMethod()
                    .DeclaringType.Name +
                    "." +
                    MethodBase.GetCurrentMethod()
                    .Name + "()";

                throw objEx;
            }
            catch (Exception ex)
            {
                clsException objEx =
                    new clsException(
                        ex,
                        TypeOfError.ApplicationError);

                objEx.ErrorPath += "\\" +
                    MethodBase.GetCurrentMethod()
                    .DeclaringType.Name +
                    "." +
                    MethodBase.GetCurrentMethod()
                    .Name + "()";

                throw objEx;
            }
        }
    }


    /* =========================================
       MONTHLY TREND CLASS
    ========================================= */

    public class clsMonthlyTrend
    {
        public string MonthName { get; set; }

        public decimal GridValue { get; set; }

        public decimal SolarValue { get; set; }

        public decimal DGValue { get; set; }
    }


    /* =========================================
       DEPARTMENT CLASS
    ========================================= */

    public class clsDepartmentConsumption
    {
        public string DepartmentName { get; set; }

        public decimal EnergyValue { get; set; }

        public decimal KVAHValue { get; set; }
    }


    /* =========================================
       MACHINE PERFORMANCE CLASS
    ========================================= */

    public class clsMachinePerformance
    {
        public string MachineName { get; set; }

        public string Department { get; set; }

        public decimal LiveKW { get; set; }

        public decimal Utilization { get; set; }

        public string HealthStatus { get; set; }

        public string MachineStatus { get; set; }

        public decimal TodayEnergy { get; set; }

        public decimal CostPerHour { get; set; }

        public decimal PowerFactor { get; set; }
    }


    /* =========================================
       POWER QUALITY CLASS
    ========================================= */

    public class clsPowerQuality
    {
        public decimal Voltage { get; set; }

        public decimal CurrentValue { get; set; }

        public decimal FrequencyValue { get; set; }

        public decimal PowerFactor { get; set; }

        public decimal ActivePower { get; set; }

        public decimal ReactivePower { get; set; }

        public decimal ApparentPower { get; set; }
    }


    /* =========================================
       LOAD CURVE CLASS
    ========================================= */

    public class clsEnergyLoadCurve
    {
        public string TimeLabel { get; set; }

        public decimal DemandKW { get; set; }
    }


    /* =========================================
       ESG DASHBOARD CLASS
    ========================================= */

    public class clsESGDashboard
    {
        public decimal CarbonReduction { get; set; }

        public decimal RenewableShare { get; set; }

        public string ESGRating { get; set; }
    }
}