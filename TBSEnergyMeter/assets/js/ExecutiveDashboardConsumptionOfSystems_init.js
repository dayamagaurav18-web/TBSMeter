var ExecutiveDashboardConsumptionOfSystems = (function () {

    var deptChart = null;

    // ==========================================
    // LOAD DATA
    // ==========================================
    var loadExecutiveDashboardConsumptionOfSystems = function (FromDate, ToDate) {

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
            }
        });
    };

    // ==========================================
    // BIND CHART
    // ==========================================
    function bindDepartmentChart(list) {

        if (!list || list.length === 0)
            return;

        var labels = [];
        var values = [];

        $.each(list, function (i, item) {

            labels.push(item.DepartmentName);
            values.push(Number(item.EnergyValue || 0));

        });

        // Destroy old chart
        if (deptChart && typeof deptChart.destroy === "function") {
            deptChart.destroy();
        }

        var canvas = document.getElementById("deptChart");

        if (!canvas)
            return;

        deptChart = new Chart(canvas, {

            type: 'bar',

            data: {
                labels: labels,

                datasets: [{
                    label: 'Energy Consumption',
                    data: values,

                    backgroundColor: [
                        '#4169E1',
                        '#ef4444',
                        '#f4a300',
                        '#10b981',
                        '#6b7280'
                    ],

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
                    }
                },

                scales: {
                    x: {
                        beginAtZero: true,
                        ticks: {
                            color: '#012778'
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