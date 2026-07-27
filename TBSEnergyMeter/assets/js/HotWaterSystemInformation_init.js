var HotWaterSystemInformation = (function () {

    // ==========================================
    // LOAD DATA
    // ==========================================
    var loadHotWaterSystemInformation = function (SelectedDate) {

        $.ajax({
            type: "POST",
            url: "TBSEnergyMeterDashboard.asmx/HotWaterSystemInformation",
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

                console.log("Hot Water System Data :", data);

                bindHotWaterSystem(data);
            },

            error: function (xhr) {
                console.log(xhr.responseText);
            }
        });
    };

    // ==========================================
    // BIND DATA
    // ==========================================
    function bindHotWaterSystem(data) {

        if (!data)
            return;

        var row = $.isArray(data) ? data[0] : data;

        var chilledWater =
        parseFloat(row.ChilledWaterValue || 0);

        var heatPump1 =
        parseFloat(row.WattsHeatPump1value || 0);

        var heatPump2 =
        parseFloat(row.WattsHeatPump2value || 0);

        var secPump1 =
        parseFloat(row.WattsHWSSECPUMPBlk1value || 0);

        var secPump2 =
        parseFloat(row.WattsHWSSECPUMPBlk2value || 0);

        var heatWaterPump =
        parseFloat(row.WattsHWSPumpsvalue || 0);

        $("#lblChilledWater").html(
        chilledWater.toFixed(2) + "<sup> kW</sup>"
    );

        $("#lblHeatPump1").html(
        heatPump1.toFixed(2) + "<sup> kW</sup>"
    );

        $("#lblHeatPump2").html(
        heatPump2.toFixed(2) + "<sup> kW</sup>"
    );

        $("#lblSecPump1").html(
        secPump1.toFixed(2) + "<sup> kW</sup>"
    );

        $("#lblSecPump2").html(
        secPump2.toFixed(2) + "<sup> kW</sup>"
    );

        $("#lblHeatWaterPump").html(
        heatWaterPump.toFixed(2) + "<sup> kW</sup>"
    );

        updateStatus("#h_cw", chilledWater);
        updateStatus("#h_hp1", heatPump1);
        updateStatus("#h_hp2", heatPump2);
        updateStatus("#h_sp1", secPump1);
        updateStatus("#h_sp2", secPump2);
        updateStatus("#h_hwp", heatWaterPump);
    }

    // ==========================================
    // UPDATE STATUS
    // ==========================================
    function updateStatus(nodeId, value) {

        value = Number(value || 0);

        if (value > 0) {

            $(nodeId)
                .removeClass("off")
                .addClass("on");

            $(nodeId)
                .find(".n-status")
                .removeClass("off")
                .addClass("on")
                .html('<span class="dot on"></span>On');
        }
        else {

            $(nodeId)
                .removeClass("on")
                .addClass("off");

            $(nodeId)
                .find(".n-status")
                .removeClass("on")
                .addClass("off")
                .html('<span class="dot off"></span>Off');
        }
    }

    // ==========================================
    // INIT
    // ==========================================
    var init = function (SelectedDate) {

        loadHotWaterSystemInformation(SelectedDate);

    };

    return {
        init: init
    };

})();