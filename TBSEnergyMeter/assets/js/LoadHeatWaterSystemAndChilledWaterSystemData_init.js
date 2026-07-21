var LoadHeatWaterAndChilledWaterSystemData = (function () {
    var trendChart = null;
    var heatWaterData = [];
    var chilledWaterData = [];

    var clickableParameters = [
        "Condenser Inlet Temperature",
        "Condenser Outlet Temperature",
        "Evaporator Inlet Temperature",
        "Evaporator Outlet Temperature",
        "Condenser Inlet Temperature (°C)",
        "Condenser Outlet Temperature (°C)",
        "Evaporator Inlet Temperature (°C)",
        "Evaporator Outlet Temperature (°C)"
    ];

    var initDataTable = function (tableSelector) {

        if ($.fn.DataTable.isDataTable(tableSelector)) {

            $(tableSelector).DataTable().destroy();
        }

        $(tableSelector).DataTable({
            destroy: true,
            responsive: true,
            paging: true,
            pageLength: 10,
            searching: true,
            ordering: true,
            info: true,
            autoWidth: false
        });
    };
    var createTrendModal = function () {
        if ($("#trendChartModal").length > 0)
            return;

        $("body").append(`
<div class="modal fade"
     id="trendChartModal"
     tabindex="-1">

    <div class="modal-dialog modal-lg modal-dialog-centered">
        <div class="modal-content trend-popup">
            <div class="modal-header border-0 pb-2">
                <h5 class="modal-title fw-bold"
                    id="trendTitle">
                    Trend Analysis
                </h5>
                <button type="button"
                        class="btn-close"
                        data-bs-dismiss="modal">
                </button>
            </div>
            <div class="modal-body pt-0">
                <div class="d-flex justify-content-end mb-3" >
                    <select id="trendFilter"
                            class="form-select trend-filter" style="width:150px;">
                        <option value="Hourly">
                            Hourly
                        </option>
                        <option value="Daily">
                            Daily
                        </option>
                        <option value="Monthly">
                            Monthly
                        </option>
                    </select>
                </div>
                <div class="chart-card">
                    <canvas id="trendChartCanvas"
                            height="120">
                    </canvas>
                </div>
            </div>
        </div>
    </div>
</div>

        `);
    };
    var loadTrendChart = function (
        systemType,
        parameter
    ) {
        createTrendModal();
        $("#trendTitle").html(
            systemType +
            " - " +
            parameter

        );

        var labels = [];

        var chartData = [];

        var filterType =
            $("#trendFilter").val() || "Hourly";
        if (systemType === "HWS") {

            $.each(heatWaterData, function (i, item) {

                if (item.Parameter === parameter) {

                    if (filterType === "Hourly") {

                        labels = [
                            "Heat Pump 01",
                            "Heat Pump 02"
                        ];
                    }

                    if (filterType === "Daily") {

                        labels = [
                            "Day 1",
                            "Day 2"
                        ];
                    }

                    if (filterType === "Monthly") {

                        labels = [
                            "Month 1",
                            "Month 2"
                        ];
                    }

                    chartData = [

                        parseFloat(
                            item.HeatPump01
                        ) || 0,

                        parseFloat(
                            item.HeatPump02
                        ) || 0
                    ];
                }
            });
        }
        if (systemType === "CHWS") {

            $.each(chilledWaterData, function (i, item) {

                if (item.Parameter === parameter) {

                    if (filterType === "Hourly") {

                        labels = [
                            "Chiller 01",
                            "Chiller 02",
                            "Chiller 03"
                        ];
                    }

                    if (filterType === "Daily") {

                        labels = [
                            "Day 1",
                            "Day 2",
                            "Day 3"
                        ];
                    }

                    if (filterType === "Monthly") {

                        labels = [
                            "Month 1",
                            "Month 2",
                            "Month 3"
                        ];
                    }

                    chartData = [

                        parseFloat(
                            item.Chiller01
                        ) || 0,

                        parseFloat(
                            item.Chiller02
                        ) || 0,

                        parseFloat(
                            item.Chiller03
                        ) || 0
                    ];
                }
            });
        }

        if (trendChart !== null) {

            trendChart.destroy();
        }
        var ctx =
            document.getElementById(
                "trendChartCanvas"
            );

        trendChart = new Chart(ctx, {

            type: 'line',

            data: {

                labels: labels,

                datasets: [{

                    label: parameter,

                    data: chartData,

                    borderColor: '#2563eb',

                    backgroundColor:
                        'rgba(37,99,235,0.12)',

                    fill: true,

                    tension: 0.4,

                    borderWidth: 3,

                    pointRadius: 4,

                    pointHoverRadius: 6
                }]
            },

            options: {

                responsive: true,

                maintainAspectRatio: false,

                plugins: {

                    legend: {

                        display: false
                    }
                },

                scales: {

                    y: {

                        beginAtZero: true,

                        grid: {

                            color: '#edf2f7'
                        }
                    },

                    x: {

                        grid: {

                            display: false
                        }
                    }
                }
            }
        });

        /* =================================================
           SHOW MODAL
        ================================================= */

        $("#trendChartModal").modal('show');

        /* =================================================
           FILTER CHANGE
        ================================================= */

        $("#trendFilter")
            .off("change")
            .on("change", function () {

                loadTrendChart(
                    systemType,
                    parameter
                );
            });
    };

    /* =====================================================
       LOAD HEAT WATER SYSTEM
    ===================================================== */

    var loadHeatWaterSystem = function (Companyid) {

        var container =
            $("#heatWaterBody");

        $.ajax({

            type: "POST",

            url:
                "TBSEnergyMeterDashboard.asmx/GetHeatWaterSystemStatus",

            data:
                JSON.stringify({
                    Companyid: Companyid
                }),

            contentType:
                "application/json; charset=utf-8",

            dataType:
                "json",

            beforeSend: function () {

                container.html(`

<tr>

    <td colspan="3"
        class="text-center">

        Loading...

    </td>

</tr>

                `);
            },

            success: function (response) {

                container.empty();

                heatWaterData =
                    response.d;

                if (!response.d ||
                    response.d.length === 0) {

                    container.html(`

<tr>

    <td colspan="3"
        class="text-center">

        No Data Found

    </td>

</tr>

                    `);

                    return;
                }

                var html = '';

                $.each(response.d, function (i, item) {

                    var isClickable =
                        clickableParameters.includes(
                            item.Parameter
                        );

                    var valueHtml = '';

                    if (isClickable) {

                        valueHtml = `

<span class="trend-value"
      data-system="HWS"
      data-parameter="${item.Parameter}">

    ${item.HeatPump01 || '-'}

</span>

                        `;
                    }
                    else {

                        valueHtml =
                            item.HeatPump01 || '-';
                    }

                    html += `

<tr>

    <td class="parameter-cell">

        ${item.Parameter || '-'}

    </td>

    <td>

        ${valueHtml}

    </td>

    <td>

        ${item.HeatPump02 || '-'}

    </td>

</tr>

                    `;
                });

                container.html(html);

                initDataTable(
                    "#tblHeatWaterSystem"
                );
            },

            error: function () {

                container.html(`

<tr>

    <td colspan="3"
        class="text-danger text-center">

        Failed To Load Data

    </td>

</tr>

                `);
            }
        });
    };

    /* =====================================================
       LOAD CHILLED WATER SYSTEM
    ===================================================== */

    var loadChilledWaterSystem = function (Companyid) {

        var container =
            $("#chilledWaterBody");

        $.ajax({

            type: "POST",

            url:
                "TBSEnergyMeterDashboard.asmx/GetChilledWaterSystemStatus",

            data:
                JSON.stringify({
                    Companyid: Companyid
                }),

            contentType:
                "application/json; charset=utf-8",

            dataType:
                "json",

            beforeSend: function () {

                container.html(`

<tr>

    <td colspan="4"
        class="text-center">

        Loading...

    </td>

</tr>

                `);
            },

            success: function (response) {

                container.empty();

                chilledWaterData =
                    response.d;

                if (!response.d ||
                    response.d.length === 0) {

                    container.html(`

<tr>

    <td colspan="4"
        class="text-center">

        No Data Found

    </td>

</tr>

                    `);

                    return;
                }

                var html = '';

                $.each(response.d, function (i, item) {

                    var isClickable =
                        clickableParameters.includes(
                            item.Parameter
                        );

                    var valueHtml = '';

                    if (isClickable) {

                        valueHtml = `

<span class="trend-value"
      data-system="CHWS"
      data-parameter="${item.Parameter}">

    ${item.Chiller01 || '-'}

</span>

                        `;
                    }
                    else {

                        valueHtml =
                            item.Chiller01 || '-';
                    }

                    html += `

<tr>

    <td class="parameter-cell">

        ${item.Parameter || '-'}

    </td>

    <td>

        ${valueHtml}

    </td>

    <td>

        ${item.Chiller02 || '-'}

    </td>

    <td>

        ${item.Chiller03 || '-'}

    </td>

</tr>

                    `;
                });

                container.html(html);

                initDataTable(
                    "#tblChilledWaterSystem"
                );
            },

            error: function () {

                container.html(`

<tr>

    <td colspan="4"
        class="text-danger text-center">

        Failed To Load Data

    </td>

</tr>

                `);
            }
        });
    };

    /* =====================================================
       CLICK EVENT
    ===================================================== */

    $(document).on(
        "click",
        ".trend-value",
        function () {

            var systemType =
                $(this).data("system");

            var parameter =
                $(this).data("parameter");

            loadTrendChart(
                systemType,
                parameter
            );
        });

    /* =====================================================
       PUBLIC METHODS
    ===================================================== */

    return {

        init: function (Companyid) {

            loadHeatWaterSystem(
                Companyid
            );

            loadChilledWaterSystem(
                Companyid
            );
        }
    };

})();