var ExecutiveDashboardConsumptionOfSystems = (function () {

    var deptChart = null;

    // ==========================================
    // FIXED COLORS PER SYSTEM
    // ==========================================
    var SYSTEM_COLORS = {
        'Chiller Systems': '#4169E1',
        'Utility': '#f4a300',
        'Hot Water Systems': '#ef4444'
    };
    var DEFAULT_COLOR = '#6b7280';

    // ==========================================
    // FORMAT HELPERS
    // ==========================================
    function formatKWh(value) {
        return Number(value || 0).toLocaleString('en-IN', {
            maximumFractionDigits: 2,
            minimumFractionDigits: 0
        });
    }

    function formatDateLabel(dateString) {
        var parsed = new Date(dateString);

        if (isNaN(parsed.getTime())) {
            return dateString || '';
        }

        return parsed.toLocaleDateString('en-IN', {
            day: '2-digit', month: 'short', year: 'numeric'
        });
    }

    // ==========================================
    // LOAD DATA
    // ==========================================
    var loadExecutiveDashboardConsumptionOfSystems = function (FromDate, ToDate) {

        $('#deptChartSubtitle').text(
            'Consumption from ' + formatDateLabel(FromDate) + ' to ' + formatDateLabel(ToDate)
        );

        $.ajax({
            type: "POST",
            url: "TBSEnergyMeterDashboard.asmx/ExecutiveDashboardConsumptionOfSystems",
            data: JSON.stringify({ FromDate: FromDate, ToDate: ToDate }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",

            success: function (response) {

                var data = response.d;

                if (typeof data === "string") {
                    data = JSON.parse(data);
                }

                bindDepartmentChart(data);
            },

            error: function (xhr) {
                console.log(xhr.responseText);
                bindDepartmentChart([]);
            }
        });
    };

    // ==========================================
    // BIND CHART
    // ==========================================
    function bindDepartmentChart(list) {

        var canvas = document.getElementById("deptChart");
        var emptyState = document.getElementById("deptChartEmpty");

        if (!canvas)
            return;

        // Destroy old chart
        if (deptChart && typeof deptChart.destroy === "function") {
            deptChart.destroy();
            deptChart = null;
        }

        var hasData = list && list.length > 0 &&
            list.some(function (item) { return Number(item.EnergyValue || 0) !== 0; });

        if (!hasData) {
            canvas.style.display = 'none';
            if (emptyState) emptyState.style.display = 'block';
            return;
        }

        canvas.style.display = 'block';
        if (emptyState) emptyState.style.display = 'none';

        var labels = [];
        var values = [];
        var colors = [];

        $.each(list, function (i, item) {

            labels.push(item.DepartmentName);
            values.push(Number(item.EnergyValue || 0));
            colors.push(SYSTEM_COLORS[item.DepartmentName] || DEFAULT_COLOR);

        });

        deptChart = new Chart(canvas, {

            type: 'bar',

            data: {
                labels: labels,

                datasets: [{
                    label: 'Energy Consumption (kWh)',
                    data: values,

                    backgroundColor: colors,

                    borderRadius: 8,
                    barThickness: 24
                }]
            },

            options: {

                indexAxis: 'y',

                responsive: true,
                maintainAspectRatio: false,

                plugins: {
                    legend: {
                        display: false
                    },

                    tooltip: {
                        callbacks: {
                            label: function (context) {
                                return formatKWh(context.parsed.x) + ' kWh';
                            }
                        }
                    }
                },

                scales: {
                    x: {
                        beginAtZero: true,
                        ticks: {
                            color: '#012778',
                            callback: function (value) {
                                return formatKWh(value) + ' kWh';
                            }
                        }
                    },
                    y: {
                        ticks: {
                            color: '#012778'
                        }
                    }
                }
            }
        });
    }

    // ==========================================
    // INIT
    // ==========================================
    var init = function (FromDate, ToDate) {
        loadExecutiveDashboardConsumptionOfSystems(FromDate, ToDate);
    };

    return {
        init: init
    };

})();