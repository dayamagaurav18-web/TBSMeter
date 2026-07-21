var MachineMonitoring = (function () {

    var loadMachines = function (PlantID) {
        $.ajax({
            type: "POST",
            url: "TBSEnergyMeterDashboard.asmx/GetMachineMonitoring",
            data: JSON.stringify({
                PlantID: PlantID
            }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                var data = response.d;
                console.log(data);
                renderMachineGrid(data);
            },
            error: function (xhr) {
                console.log(xhr);
            }
        });
    };

    /* =========================================
       STATUS BADGE
    ========================================= */
    var getStatus = function (status) {
        status = status ? status.toLowerCase() : "offline";

        if (status === "online" || status === "on") {
            return `
                <span class="status-badge status-on" style="background-color: #d1fae5; color: #065f46; padding: 4px 10px; border-radius: 20px; font-weight: bold; font-size: 11px; display: inline-flex; align-items: center; gap: 4px; letter-spacing: 0.5px;">
                    <span class="status-icon-check" style="background: #10b981; color: white; border-radius: 50%; width: 14px; height: 14px; display: inline-flex; align-items: center; justify-content: center; font-size: 9px;">✓</span> ON
                </span>
            `;
        }

        return `
            <span class="status-badge status-off" style="background-color: #f1f5f9; color: #64748b; padding: 4px 10px; border-radius: 20px; font-size: 11px; display: inline-flex; align-items: center; gap: 6px; font-weight: bold;">
                <span class="status-dot-off" style="width: 8px; height: 8px; background-color: #94a3b8; border-radius: 50%;"></span> OFF
            </span>
        `;
    };

    /* =========================================
       DYNAMIC COMPONENT CARD SUB-GRID GENERATORS
    ========================================= */
    var getChwsSubGridHTML = function() {
        return `
        <div class="sub-card-wrapper" style="background: #ffffff; border-radius: 12px; padding: 16px; border: 1px solid #e2e8f0; box-shadow: inset 0 2px 4px rgba(0,0,0,0.02);">
            <div style="font-weight: 700; color: #012778fa; margin-bottom: 12px; font-size: 14px; display: flex; align-items: center; gap: 6px;">
                <span style="color: #2196f3;">●</span> Chilled Water System Assets
            </div>
            <div style="display: grid; grid-template-columns: repeat(auto-fill, minmax(440px, 1fr)); gap: 16px;">
                ${renderSubAssetCard("Chiller", "97%", "90%", "99%", "", "CHILLER_TABLE")}
                ${renderSubAssetCard("CHW Pump", "95%", "87%", "96%", "", "PUMP")}
                ${renderSubAssetCard("Cooling Tower", "94%", "85%", "97%", "", "CT")}
            </div>
        </div>`;
    };

    var getHwsSubGridHTML = function() {
        return `
        <div class="sub-card-wrapper" style="background: #ffffff; border-radius: 12px; padding: 16px; border: 1px solid #e2e8f0; box-shadow: inset 0 2px 4px rgba(0,0,0,0.02);">
            <div style="font-weight: 700; color: #012778fa; margin-bottom: 12px; font-size: 14px; display: flex; align-items: center; gap: 6px;">
                <span style="color: #ff6b35;">●</span> Heat Water System Assets
            </div>
            <div style="display: grid; grid-template-columns: repeat(auto-fill, minmax(440px, 1fr)); gap: 16px;">
                ${renderSubAssetCard("Heat Pump", "96%", "83%", "98%", "", "HEATPUMP_TABLE")}
                ${renderSubAssetCard("HW Pump", "94%", "81%", "95%", "", "HWPUMP")}
            </div>
        </div>`;
    };

    var renderSubAssetCard = function(title, pf, util, health, footerText, actionToken) {
        return `
        <div class="sub-asset-item" 
             data-action="${actionToken}"
             style="background: #ffffff; border: 1px solid #e2e8f0; border-radius: 14px; padding: 16px; display: flex; flex-direction: column; justify-content: space-between; box-shadow: 0 2px 6px rgba(0,0,0,0.02); cursor: pointer; transition: border-color 0.2s;">
            <div>
                <div style="font-size: 16px; font-weight: 700; color: #012778fa; margin-bottom: 12px;">${title}</div>
                
                <div style="display: flex; gap: 8px; margin-bottom: 14px;">
                    <div style="background: #f8fafc; border: 1px solid #f1f5f9; border-radius: 8px; padding: 6px 10px; flex: 1; text-align: center;">
                        <div style="font-size: 9px; color: #94a3b8; font-weight: 600; text-transform: uppercase;">PF</div>
                        <div style="font-size: 14px; font-weight: 700; color: #10b981; margin-top: 2px;">${pf}</div>
                    </div>
                    <div style="background: #f8fafc; border: 1px solid #f1f5f9; border-radius: 8px; padding: 6px 10px; flex: 1; text-align: center;">
                        <div style="font-size: 9px; color: #94a3b8; font-weight: 600; text-transform: uppercase;">Util</div>
                        <div style="font-size: 14px; font-weight: 700; color: #10b981; margin-top: 2px;">${util}</div>
                    </div>
                    <div style="background: #f8fafc; border: 1px solid #f1f5f9; border-radius: 8px; padding: 6px 10px; flex: 1; text-align: center;">
                        <div style="font-size: 9px; color: #94a3b8; font-weight: 600; text-transform: uppercase;">Health</div>
                        <div style="font-size: 14px; font-weight: 700; color: #10b981; margin-top: 2px;">${health}</div>
                    </div>
                </div>
            </div>
        </div>`;
    };

    /* =========================================
       GRID VIEW - 2-Card Render Layout
    ========================================= */
    var renderMachineGrid = function (machines) {
        var grid = document.getElementById('machineGrid');
        if (!grid) return;

        grid.style.display = 'grid';
        grid.style.gridTemplateColumns = '1fr 1fr'; 
        grid.style.gap = '24px';
        grid.style.backgroundColor = '';
        grid.style.padding = '20px';
        grid.style.borderRadius = '12px';

        var html = '';

        $.each(machines.slice(0, 2), function (i, m) {
            var machineKey = m.MachineName.toUpperCase().replace(/[\s\W]/g, ''); 
            
            var healthColor = '#ef4444'; 
            if (m.Health >= 90) healthColor = '#10b981'; 
            else if (m.Health >= 70) healthColor = '#f59e0b'; 

            html += `
            <div class="chiller-card" 
                 data-target="${machineKey}"
                 style="background: #fff; border-radius: 16px; padding: 24px; box-shadow: 0 4px 14px rgba(0,0,0,0.04); border: 1px solid #eef1f6; display: flex; flex-direction: column; box-sizing: border-box; cursor: pointer; transition: transform 0.2s, box-shadow 0.2s;">
                
                <div class="chiller-header" style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 2px;">
                    <div>
                        <div class="chiller-name" style="font-weight: bold; font-size: 18px; color: #012778fa;">${m.MachineName}</div>
                    </div>
                    ${getStatus(m.Status)}
                </div>
                
                <div class="chiller-metrics-grid" style="display: flex; flex-wrap: wrap; gap: 12px; margin-bottom: 20px;">
                    <div class="metric-box" style="background: #f8fafc; border-radius: 12px; padding: 14px 16px; flex: 1 1 calc(33.33% - 8px); min-width: 80px;">
                        <div class="metric-label" style="font-size: 10px; color: #94a3b8; font-weight: 600; text-transform: uppercase;">PF</div>
                        <div class="metric-value" style="color: #10b981; font-weight: bold; font-size: 18px; margin-top: 4px;">${m.Temperature}%</div>
                    </div>
                    <div class="metric-box" style="background: #f8fafc; border-radius: 12px; padding: 14px 16px; flex: 1 1 calc(33.33% - 8px); min-width: 80px;">
                        <div class="metric-label" style="font-size: 10px; color: #94a3b8; font-weight: 600; text-transform: uppercase;">Utilization</div>
                        <div class="metric-value" style="color: #012778fa; font-weight: bold; font-size: 18px; margin-top: 4px;">${m.Utilization}%</div>
                    </div>
                    <div class="metric-box" style="background: #f8fafc; border-radius: 12px; padding: 14px 16px; flex: 1 1 calc(33.33% - 8px); min-width: 80px;">
                        <div class="metric-label" style="font-size: 10px; color: #94a3b8; font-weight: 600; text-transform: uppercase;">Health</div>
                        <div class="metric-value" style="color: ${healthColor}; font-weight: bold; font-size: 18px; margin-top: 4px;">${m.Health}%</div>
                    </div>
                </div>
                
                <div class="chiller-separator" style="border-top: 1px dashed #e2e8f0; margin-bottom: 10px; width: 100%;"></div>
                
                <div class="chiller-footer" style="display: flex; justify-content: space-between; align-items: center; font-size: 13px;">
                    <span class="load-label" style="color: #94a3b8;">Inlet Temp :</span>
                    <span style="color: #2563eb; font-weight: bold; font-size: 16px;">10.5 °C</span>
                    <span class="load-label" style="color: #94a3b8;">Outlet Temp :</span>
                    <span style="color: #2563eb; font-weight: bold; font-size: 16px;">6.5 °C</span>
                    
                    
                    <span class="load-label" style="color: #94a3b8;">Current load</span>
                    <span class="load-value" style="color: #2563eb; font-weight: bold; font-size: 16px;">${Number(m.ActiveLoadKW).toLocaleString()} KW</span>
                </div>
            </div>
            `;
        });

        html += `
            <div id="panel-CHWS" style="grid-column: span 2; display: none; margin-top: -8px; margin-bottom: 8px;">
                ${getChwsSubGridHTML()}
            </div>
            <div id="panel-HWS" style="grid-column: span 2; display: none; margin-top: -8px; margin-bottom: 8px;">
                ${getHwsSubGridHTML()}
            </div>
        `;

        grid.innerHTML = html;

        /* =========================================
           LEVEL 1 EVENT HANDLERS (System Level)
        ========================================= */
        $(grid).find('.chiller-card').on('click', function() {
            var targetPanelId = 'panel-' + $(this).attr('data-target');
            
            if ($('#' + targetPanelId).is(':visible')) {
                // If closing the main panel, slide up the tables too
                $('#' + targetPanelId).slideUp(250);
                $(this).css('border-color', '#eef1f6');
                $('#cardChilledWaterSystemTable, #cardHeatWaterSystemTable').stop(true, true).slideUp(200);
            } else {
                // When switching between systems, reset everything cleanly
                $('#panel-CHWS, #panel-HWS').not('#' + targetPanelId).slideUp(200);
                $('.chiller-card').not(this).css('border-color', '#eef1f6');
                
                // Hide both data tables immediately during the switch
                $('#cardChilledWaterSystemTable, #cardHeatWaterSystemTable').stop(true, true).hide();
                $('.sub-asset-item').css('border-color', '#e2e8f0');
                
                $('#' + targetPanelId).slideDown(300);
                $(this).css('border-color', '#2563eb'); 
            }
        });

        /* =========================================
           LEVEL 2 EVENT HANDLERS (Sub-Asset Click Actions)
        ========================================= */
        // Listen for Chiller sub-card clicks
        $(grid).on('click', '.sub-asset-item[data-action="CHILLER_TABLE"]', function(e) {
            e.stopPropagation(); 
            
            // Toggle sub-card active border styles
            $('.sub-asset-item').css('border-color', '#e2e8f0');
            $(this).css('border-color', '#2196f3');

            // CRITICAL FIX: Instantly force-hide the Heat Water table layout
            $('#cardHeatWaterSystemTable').stop(true, true).hide();
            
            // Safely transition the Chilled Water table view
            $('#cardChilledWaterSystemTable').stop(true, true).slideDown(350, function() {
                $('html, body').animate({
                    scrollTop: $("#cardChilledWaterSystemTable").offset().top - 40
                }, 500);
            });
        });

        // Listen for Heat Pump sub-card clicks
        $(grid).on('click', '.sub-asset-item[data-action="HEATPUMP_TABLE"]', function(e) {
            e.stopPropagation();

            // Toggle sub-card active border styles
            $('.sub-asset-item').css('border-color', '#e2e8f0');
            $(this).css('border-color', '#ff6b35');

            // CRITICAL FIX: Instantly force-hide the Chilled Water table layout
            $('#cardChilledWaterSystemTable').stop(true, true).hide();
            
            // Safely transition the Heat Water table view
            $('#cardHeatWaterSystemTable').stop(true, true).slideDown(350, function() {
                $('html, body').animate({
                    scrollTop: $("#cardHeatWaterSystemTable").offset().top - 40
                }, 500);
            });
        });
    }; // <-- Fixed syntax block: closed the renderMachineGrid function cleanly here

    return {
        init: function (PlantID) {
            loadMachines(PlantID);
        }
    };

})();