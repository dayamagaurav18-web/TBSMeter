var ChilledWaterSystemInformation = (function () {

    // ==========================================
    // LOAD DATA
    // ==========================================
    var loadChilledWaterSystemInformation = function (SelectedDate) {

        $.ajax({
            type: "POST",
            url: "TBSEnergyMeterDashboard.asmx/ChilledWaterSystemInformation",
            data: JSON.stringify({
                SelectedDate: SelectedDate
            }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",

            success: function (response) {

                var data = response.d;

                if (typeof data === "string") {
                    data = JSON.parse(data);
                }
                console.log("Chilled Water System Data :", data);

                bindChilledWaterSystem(data);
            },

            error: function (xhr) {
                console.log(xhr.responseText);
            }
        });
    };

    // ==========================================
    // BIND DATA
    // ==========================================
    function bindChilledWaterSystem(data) {

        if (!data)
            return;

        var row = $.isArray(data) ? data[0] : data;


        // ---- Cooling Tower ----
        var coolingTower =
        parseFloat(row.Total_CTFan_OK_Sum || 0);
        var coolingTowerStatus = row.CoolingTowerStatus || "OFF";

        // ---- Condenser Pump ----
        var condPump =
        parseFloat(row.Total_CondPump_OK_Sum || 0);
        var condPumpStatus = row.CondPumpStatus || "OFF";

        // ---- Chillers ----
        var chiller1 =
        parseFloat(row.Chiller_1_Sum || 0);
        var chiller1Status = row.Chiller_1_Status || "OFF";

        var chiller2 =
        parseFloat(row.Chiller_2_Sum || 0);
        var chiller2Status = row.Chiller_2_Status || "OFF";

        var chiller3 =
        parseFloat(row.Chiller_3_Sum || 0);
        var chiller3Status = row.Chiller_3_Status || "OFF";

        // ---- Secondary Pump (CWS Sec Pump) ----
        var secPump =
        parseFloat(row.Total_CWSSecPump_OK_Sum || 0);
        var secPumpStatus = row.CWSSecPumpStatus || "OFF";

        // ---- Primary Pump ----
        var priPump =
        parseFloat(row.Total_PriPump_OK_Sum || 0);
        var priPumpStatus = row.PriPumpStatus || "OFF";
        // ---- Bind values + status + visuals, all scoped from each node's own id ----
        bindNode("#c_ct", coolingTower, coolingTowerStatus, "#c_ctDot", "#sc_ctDot");
        bindNode("#c_cp", condPump, condPumpStatus, "#c_cpDot", "#sc_cpDot");
        bindNode("#c_ch1", chiller1, chiller1Status, "#ch1Dot", "#sch1Dot");
        bindNode("#c_ch2", chiller2, chiller2Status, "#ch2Dot", "#sch2Dot");
        bindNode("#c_ch3", chiller3, chiller3Status, "#ch3Dot", "#Sch3Dot");
        bindNode("#c_sp", secPump, secPumpStatus, "#spDot", "#sspDot");
        bindNode("#c_pp", priPump, priPumpStatus, "#ppDot", "#sppDot");
    }

    // ==========================================
    // BIND NODE (value + status text + on/off visuals)
    // Everything is scoped from the node's own id (e.g. "#c_ct"),
    // no separate lit*Val / lit*Status ids required.
    // ==========================================
    function bindNode(nodeSel, value, statusText, statusRowSel, dotSel) {


        // value (".n-val .val" inside the node)
        $(nodeSel).find(".n-val .val").html(Number(value || 0).toFixed(2));

        // status text (".status-text" inside the status row)
        $(statusRowSel).find(".status-text").html(statusText);

        updateStatus(nodeSel, statusRowSel, dotSel, statusText);
    }

    // ==========================================
    // UPDATE STATUS (node card + status row + dot)
    // ==========================================
    function updateStatus(nodeSel, statusRowSel, dotSel, statusText) {

        var isOn = (String(statusText).toUpperCase() === "ON");

        if (isOn) {
            $(nodeSel)
                .removeClass("off warn")
                .addClass("on");

            $(statusRowSel)
                .removeClass("off")
                .addClass("on");

            $(dotSel)
                .removeClass("off")
                .addClass("on");
        }
        else {
            $(nodeSel)
                .removeClass("on warn")
                .addClass("off");

            $(statusRowSel)
                .removeClass("on")
                .addClass("off");

            $(dotSel)
                .removeClass("on")
                .addClass("off");
        }
    }

    // ==========================================
    // INIT
    // ==========================================
    var init = function (SelectedDate) {

        loadChilledWaterSystemInformation(SelectedDate);

    };

    return {
        init: init
    };

})();