var ExecutiveDashboardPeakDemandAndPowerFactorInformation = (function () {

    var peakGauge = null;
    var pfGauge = null;

    var dashboardData = {
        PeakDemand: 0,
        PeakDemandTime: "",
        PowerFactor: 0
    };

    // ==========================================
    // LOAD PEAK DEMAND
    // ==========================================
    function loadPeakDemandInformation(FromDate, ToDate) {

        $.ajax({
            type: "POST",
            url: "TBSEnergyMeterDashboard.asmx/PeakDemandInformation",
            data: JSON.stringify({ FromDate: FromDate, ToDate: ToDate }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",

            success: function (response) {

                var data = response.d;

                if (typeof data === "string") {
                    data = JSON.parse(data);
                }

                var item = $.isArray(data) ? data[0] : data;

                if (!item) {
                    showGaugeEmptyState("peakDemandGauge", "peakDemandGaugeLabel", "No peak demand data available for the selected date range.");
                    $("#peakDemandTimeLabel").text("");
                    return;
                }

                dashboardData.PeakDemand = Number(item.PeakDemandKW || item.PeakDemand || 0);
                dashboardData.PeakDemandTime = item.PeakDemandTime || "";

                renderPeakGauge();
            },

            error: function (xhr) {
                console.log(xhr.responseText);
                showGaugeEmptyState("peakDemandGauge", "peakDemandGaugeLabel", "Unable to load peak demand data.");
                $("#peakDemandTimeLabel").text("");
            }
        });
    }

    // ==========================================
    // LOAD POWER FACTOR
    // ==========================================
    function loadPowerFactorInformation(FromDate, ToDate) {
        $.ajax({
            type: "POST",
            url: "TBSEnergyMeterDashboard.asmx/PowerFactorInformation",
            data: JSON.stringify({ FromDate: FromDate, ToDate: ToDate }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                var data = typeof response.d === "string" ? JSON.parse(response.d) : response.d;

                var item = $.isArray(data) ? data[0] : data;

                if (!item) {
                    showGaugeEmptyState("powerFactorGauge", "powerFactorGaugeLabel", "No power factor data available for the selected date range.");
                    return;
                }

                dashboardData.PowerFactor = Number(item.PowerFactor || 0);
                dashboardData.PowerFactorTime = item.Time || "";

                renderPowerFactorGauge();
            },

            error: function (xhr) {
                console.log(xhr.responseText);
                showGaugeEmptyState("powerFactorGauge", "powerFactorGaugeLabel", "Unable to load power factor data.");
            }
        });
    }

    // ==========================================
    // EMPTY / ERROR STATE
    // ==========================================
    function showGaugeEmptyState(elementId, labelId, message) {
        if (elementId === "peakDemandGauge" && peakGauge) {
            peakGauge.destroy();
            peakGauge = null;
        }
        if (elementId === "powerFactorGauge" && pfGauge) {
            pfGauge.destroy();
            pfGauge = null;
        }
        $("#" + elementId).html('<div style="padding:40px 10px;color:#94a3b8;font-size:13px;">' + message + '</div>');
        setGaugeLabel(labelId, message, "#94a3b8");
    }

    // ==========================================
    // GAUGE LABEL / SUBTITLE HELPERS
    // ==========================================
    function setGaugeLabel(labelId, text, color) {
        $("#" + labelId).text(text).css("color", color);
    }

    // ==========================================
    // PEAK DEMAND GAUGE
    // ==========================================
    function renderPeakGauge() {

        if (peakGauge) {
            peakGauge.destroy();
        }

        var value = dashboardData.PeakDemand;

        var maxValue = value > 0
            ? Math.ceil(value * 1.10)
            : 100;

        peakGauge = createGauge(
            "peakDemandGauge",
            "",
            0,
            maxValue,
            value,
            "kW",
            "peak"
        );

        var ratio = maxValue > 0 ? value / maxValue : 0;
        if (ratio >= 0.85) {
            setGaugeLabel("peakDemandGaugeLabel", "Critical Load — near capacity", "#ef4444");
        } else if (ratio >= 0.60) {
            setGaugeLabel("peakDemandGaugeLabel", "High Load", "#f59e0b");
        } else {
            setGaugeLabel("peakDemandGaugeLabel", "Normal Load", "#10b981");
        }

        $("#peakDemandTimeLabel").text(
            dashboardData.PeakDemandTime ? "Occurred at " + dashboardData.PeakDemandTime : ""
        );
    }

    // ==========================================
    // POWER FACTOR GAUGE
    // ==========================================
    function renderPowerFactorGauge() {

        if (pfGauge) {
            pfGauge.destroy();
        }

        pfGauge = createGauge(
            "powerFactorGauge",
            "",
            0,
            1,
            dashboardData.PowerFactor,
            "PF",
            "pf",
            4
        );

        var pf = dashboardData.PowerFactor;
        if (pf >= 0.97) {
            setGaugeLabel("powerFactorGaugeLabel", "Excellent Power Factor", "#10b981");
        } else if (pf >= 0.95) {
            setGaugeLabel("powerFactorGaugeLabel", "Moderate Power Factor", "#f59e0b");
        } else {
            setGaugeLabel("powerFactorGaugeLabel", "Poor Power Factor — action required", "#ef4444");
        }
    }

    // ==========================================
    // CREATE GAUGE
    // ==========================================
    function createGauge(
        elementId,
        title,
        min,
        max,
        value,
        unit,
        type,
        decimals,
        width,
        height
    ) {

        width = width || 450;
        height = height || 280;

        var plotBands = [];

        if (type === "peak") {

            plotBands = [
                {
                    from: 0,
                    to: max * 0.60,
                    color: "#10b981",
                    thickness: 16
                },
                {
                    from: max * 0.60,
                    to: max * 0.85,
                    color: "#f59e0b",
                    thickness: 16
                },
                {
                    from: max * 0.85,
                    to: max,
                    color: "#ef4444",
                    thickness: 16
                }
            ];
        }
        else {

            plotBands = [
                {
                    from: 0,
                    to: 0.95,
                    color: "#ef4444",
                    thickness: 16
                },
                {
                    from: 0.95,
                    to: 0.97,
                    color: "#f59e0b",
                    thickness: 16
                },
                {
                    from: 0.97,
                    to: 1,
                    color: "#10b981",
                    thickness: 16
                }
            ];
        }

        return Highcharts.chart(elementId, {

            chart: {
                type: "gauge",
                backgroundColor: "transparent",
                width: width,
                height: height,
                spacing: [10, 10, 10, 10]
            },

            title: {
                text: title,
                align: "left",
                x: 5,
                y: 15,
                style: {
                    color: "#012778",
                    fontSize: "18px",
                    fontWeight: "700",
                    fontFamily: "system-ui, sans-serif"
                }
            },

            pane: {
                startAngle: -90,
                endAngle: 89.9,
                background: null,
                center: ["50%", "82%"],
                size: "105%"
            },

            yAxis: {
                min: min,
                max: max,

                tickPixelInterval: 45,
                tickPosition: "inside",
                tickLength: 6,
                tickWidth: 2,
                tickColor: "#012778",
                minorTickLength: 0,

                labels: {
                    distance: -26,
                    style: {
                        fontSize: "11px",
                        color: "#012778",
                        fontWeight: "600"
                    }
                },

                lineWidth: 0,
                plotBands: plotBands
            },

            series: [{
                name: title,
                data: [value],

                dataLabels: {

                    borderWidth: 0,
                    useHTML: true,
                    y: 40,

                    formatter: function () {

                        var displayValue = (decimals || decimals === 0)
                            ? Number(this.y).toFixed(decimals)
                            : Number(this.y).toLocaleString('en-IN');

                        return (
                            '<div style="text-align:center;color:#172033;font-size:28px;font-weight:800;font-family:system-ui;">' +
                            displayValue +
                            '<span style="font-size:14px;font-weight:500;color:#94a3b8;margin-left:4px;"> ' +
                            unit +
                            '</span>' +
                            '</div>'
                        );
                    }
                },

                dial: {
                    radius: "85%",
                    backgroundColor: "#1e293b",
                    baseWidth: 4,
                    topWidth: 1,
                    baseLength: "0%",
                    rearLength: "0%"
                },

                pivot: {
                    radius: 6,
                    backgroundColor: "#1e293b",
                    borderWidth: 3,
                    borderColor: "#ffffff"
                }
            }],

            credits: {
                enabled: false
            }
        });
    }

    // ==========================================
    // INIT
    // ==========================================
    function init(FromDate, ToDate) {

        loadPeakDemandInformation(FromDate, ToDate);
        loadPowerFactorInformation(FromDate, ToDate);
    }

    return {
        init: init
    };

})();