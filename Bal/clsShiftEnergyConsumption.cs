using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Reflection;
using Dal;

namespace Bal
{
    public class clsShiftEnergyConsumption
    {
        public string DayName { get; set; }
        public double Morning { get; set; }
        public double Afternoon { get; set; }
        public double Night { get; set; }

        public clsShiftEnergyConsumption()
        {
            Initialization();
        }

        public void Initialization()
        {
            try
            {
                DayName = "";
                Morning = 0;
                Afternoon = 0;
                Night = 0;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public clsShiftEnergyConsumption(SqlDataReader reader)
        {
            try
            {
                DayName = SqlDataReaderHelper.GetString(reader, "DayName");
                Morning = SqlDataReaderHelper.GetDouble(reader, "Morning");
                Afternoon = SqlDataReaderHelper.GetDouble(reader, "Afternoon");
                Night = SqlDataReaderHelper.GetDouble(reader, "Night");
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }
    }

    public class clsShiftEnergyConsumptionCollection
    {
        public List<clsShiftEnergyConsumption> lstShiftEnergy = new List<clsShiftEnergyConsumption>();
        public clsShiftEnergyConsumptionCollection(int PlantID)
        {
            try
            {
                using (SqlCommand cmd = new SqlCommand("USP_GetShiftEnergyConsumption"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@PlantID", PlantID);

                    using (SqlDataReader reader =
                        clsDAL.GetDataReader(cmd))
                    {
                        while (reader.Read())
                        {
                            lstShiftEnergy.Add(
                                new clsShiftEnergyConsumption(reader));
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }
    }
}