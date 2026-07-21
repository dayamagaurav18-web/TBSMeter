using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Reflection;
using Dal;

namespace Bal
{
    public class clsPowerQualityDashboard
    {
        public decimal Voltage { get; set; }
        public decimal Current { get; set; }
        public decimal Frequency { get; set; }
        public decimal PowerFactor { get; set; }
        public decimal THD { get; set; }
        public decimal ActiveKW { get; set; }
        public decimal KVAR { get; set; }
        public decimal KVA { get; set; }

        public List<clsVoltageTrend> lstVoltageTrend { get; set; }
        public List<clsPowerFactorTrend> lstPowerFactorTrend { get; set; }

        public clsPowerQualityDashboard()
        {
            Voltage = 0;
            Current = 0;
            Frequency = 0;
            PowerFactor = 0;
            THD = 0;
            ActiveKW = 0;
            KVAR = 0;
            KVA = 0;

            lstVoltageTrend = new List<clsVoltageTrend>();
            lstPowerFactorTrend = new List<clsPowerFactorTrend>();
        }

        public clsPowerQualityDashboard(int PlantID)
        {
            try
            {
                lstVoltageTrend = new List<clsVoltageTrend>();
                lstPowerFactorTrend = new List<clsPowerFactorTrend>();

                using (SqlCommand cmd = new SqlCommand("sp_GetPowerQualityDashboard"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@PlantID", PlantID);

                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd))
                    {

                        if (reader.Read())
                        {
                            Voltage = Convert.ToDecimal(reader["Voltage"]);
                            Current = Convert.ToDecimal(reader["Current"]);
                            Frequency = Convert.ToDecimal(reader["Frequency"]);
                            PowerFactor = Convert.ToDecimal(reader["PowerFactor"]);
                            THD = Convert.ToDecimal(reader["THD"]);
                            ActiveKW = Convert.ToDecimal(reader["ActiveKW"]);
                            KVAR = Convert.ToDecimal(reader["KVAR"]);
                            KVA = Convert.ToDecimal(reader["KVA"]);
                        }
                        
                        if (reader.NextResult())
                        {
                            while (reader.Read())
                            {
                                clsVoltageTrend obj = new clsVoltageTrend();

                                obj.ReadingTime = reader["ReadingTime"].ToString();
                                obj.RPhase = Convert.ToDecimal(reader["RPhase"]);
                                obj.YPhase = Convert.ToDecimal(reader["YPhase"]);
                                obj.BPhase = Convert.ToDecimal(reader["BPhase"]);

                                lstVoltageTrend.Add(obj);
                            }
                        }

                        if (reader.NextResult())
                        {
                            while (reader.Read())
                            {
                                clsPowerFactorTrend obj = new clsPowerFactorTrend();

                                obj.ReadingTime = reader["ReadingTime"].ToString();
                                obj.PowerFactor = Convert.ToDecimal(reader["PowerFactor"]);

                                lstPowerFactorTrend.Add(obj);
                            }
                        }

                    }
                }

            }
            catch (clsException objEx)
            {
                objEx.ErrorPath += "\\" +
                    MethodBase.GetCurrentMethod().DeclaringType.Name +
                    "." +
                    MethodBase.GetCurrentMethod().Name + "()";

                throw objEx;
            }
            catch (Exception ex)
            {
                clsException objEx =
                    new clsException(ex, TypeOfError.ApplicationError);

                objEx.ErrorPath += "\\" +
                    MethodBase.GetCurrentMethod().DeclaringType.Name +
                    "." +
                    MethodBase.GetCurrentMethod().Name + "()";

                throw objEx;
            }
        }
    }

    public class clsVoltageTrend
    {
        public string ReadingTime { get; set; }

        public decimal RPhase { get; set; }

        public decimal YPhase { get; set; }

        public decimal BPhase { get; set; }
    }

    public class clsPowerFactorTrend
    {
        public string ReadingTime { get; set; }

        public decimal PowerFactor { get; set; }
    }
}