package KPOCORRESPONDENCE::WebNodeCmds

public object AddAttachment inherits KPOCORRESPONDENCE::WebNodeCmds::CorrMenu
	override	Boolean	fEnabled = true
	override	String	fName = [KPOCORRESPONDENCE.CorrAddAttachment]
	override	String	fType = "Attachment"
end