var reportsApp = (reportsApp)?reportsApp:{};
(function () {
	var body = {
		saveUserConfig: () => {
			return Promise.resolve($.ajax({
				type: "POST",
				url: baseURL,
				data: {
					"func"		:	"reports.saveUserConfig",
					"userID"	:	reportsApp.currentUserID,
					"configData": JSON.stringify(reportsApp.currentConfig)
				}
			} ) )
			.then(function(res) {
				return Promise.resolve(res);
			} );
		},
		
		getReportParameters: (repId) => {
			return Promise.resolve($.ajax({
				type: "POST",
				url: baseURL,
				dataType: "json",
				data: {
					func: "reports.getReportParameters",
					Id: repId
				}
			} ) )
			.then(function(res) {
				return Promise.resolve(res);
			} );
		},
		
		getReportsList: (groupOfReports) => {
			return Promise.resolve($.ajax({
				type: "POST",
				url: baseURL,
				dataType: "json",
				data: {
					func: "reports.getReportsList",
					groupOfReports: groupOfReports
				}
			} ) )
			.then(function(res) {
				return Promise.resolve(res);
			} );
		},
		
		getSavedConfigsList: () => {
			return Promise.resolve($.ajax({
				type: "POST",
				url: baseURL,
				dataType: "json",
				data: {
					func: "reports.getSavedConfigsList"
				}
			} ) )
			.then(function(res) {
				return Promise.resolve(res);
			} );
		},
		
		getImgFile: () => {
			return Promise.resolve($.ajax({
				type: "POST",
				url: baseURL,
				dataType: "json",
				data: {
					func: "admin.getImgFile"
				}
			} ) )
			.then(function(res) {
				return Promise.resolve(res);
			} );
		}
	};
	reportsApp.restController = body;
})();