var reportsApp = (reportsApp)?reportsApp:{};
(function () {
	var body = {
		
		columnsCountDataSource: [
			{ "id": 1, "text": "1"},
			{ "id": 2, "text": "2"},
			{ "id": 3, "text": "3"},
			{ "id": 4, "text": "4"},
			{ "id": 5, "text": "5"},
			{ "id": 6, "text": "6"},
			{ "id": 7, "text": "7"}
		],
		
		savedConfigsDataSource: new kendo.data.DataSource({
			transport: {
				read: (options) => {
					return reportsApp.restController.getSavedConfigsList()
					.then((result) => {
						
						if (!result.ok) {
							throw new Error(result.errMsg);
						}
						options.success(result.data);
					})
					.caught((err) => {console.log(err.message)})
				}
			}
		}),
		
		reportsListDataSource: new kendo.data.DataSource({
			transport: {
				read: (options) => {
					const queryString = window.location.search;
					const urlParams = new URLSearchParams(queryString);
					const groupOfReports = urlParams.get('groupOfReports');
					return reportsApp.restController.getReportsList(groupOfReports)
					.then((result) => {
						
						if (!result.ok) {
							throw new Error(result.errMsg);
						}
						options.success(result.reportsList);
					})
					.caught((err) => {console.log(err.message)})
				}
			}
		})
	};
	
	reportsApp.dataSources = body;
})();