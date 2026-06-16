package KPOWFEXTENTION

public object RequestHandlerGroup inherits WEBDSP::RequestHandlerGroup

	override	Boolean	fEnabled = TRUE
	override	List	fRequestHandlers = { \
		{ 'KPOWFEXTENTION.Configure', KPOWFEXTENTION::Configure }, \
		{ 'kpowfextention.openDocumentsRemarksEditor', KPOWFEXTENTION::RequestHandlers::openDocumentsRemarksEditor }, \
		{ 'kpowfextention.getDocumentsRemarksValues', KPOWFEXTENTION::RequestHandlers::getDocumentsRemarksValues }, \
		{ 'kpowfextention.updateDocumentsRemarksValues', KPOWFEXTENTION::RequestHandlers::updateDocumentsRemarksValues }, \
		{ 'kpowfextention.getPacketsSummaryRemarks', KPOWFEXTENTION::RequestHandlers::getPacketsSummaryRemarks }, \
		{ 'kpowfextention.openLiveReportGrid', KPOWFEXTENTION::RequestHandlers::openLiveReportGrid }, \
		{ 'kpowfextention.getLiveReportValues', KPOWFEXTENTION::RequestHandlers::getLiveReportValues } \
	}

end
