using System;
using System.Data;
using System.Data.SqlClient;
using System.Reflection;
using Dal;

namespace Bal
{
    public class clsEnergyTargetSetting
    {
        public int PlantID { get; set; }
        public double MonthlyTargetKWH { get; set; }

        public clsEnergyTargetSetting()
        {
            PlantID = 0;
            MonthlyTargetKWH = 0;
        }

        public clsEnergyTargetSetting(int PlantID)
        {
            this.PlantID = PlantID;
            this.MonthlyTargetKWH = 0;

            try
            {
                using (SqlCommand cmd = new SqlCommand("sp_GetEnergyTarget"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@PlantID", SqlDbType.Int).Value = PlantID;

                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd, false))
                    {
                        if (reader.Read())
                        {
                            this.PlantID = SqlDataReaderHelper.GetInt(reader, "PlantID");
                            this.MonthlyTargetKWH = SqlDataReaderHelper.GetDouble(reader, "MonthlyTargetKWH");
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

        public void Save()
        {
            try
            {
                using (SqlCommand cmd = new SqlCommand("sp_SaveEnergyTarget"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@PlantID", SqlDbType.Int).Value = PlantID;
                    cmd.Parameters.Add("@MonthlyTargetKWH", SqlDbType.Decimal).Value = MonthlyTargetKWH;
                    clsDAL.Execute(cmd);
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
