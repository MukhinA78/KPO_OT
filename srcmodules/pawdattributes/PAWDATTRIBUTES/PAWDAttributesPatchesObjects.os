package PAWDATTRIBUTES

public object PAWDAttributesPatchesObjects inherits KPOCUSTRT::Patch
	override	String	fDisplay = 'PAWDAttributes'
	override	Boolean	fEnabled = true
	public		Object	AttrData = PAWDATTRIBUTES::PatchedObjects::AttrData
	public		Object	ColumnUtil = PAWDATTRIBUTES::PatchedObjects::ColumnUtil
	//public		Object	Recycle = PAWDATTRIBUTES::PatchedObjects::Recycle
	public		Object	WebNode = PAWDATTRIBUTES::PatchedObjects::WebNode
	public		Object	NodeUtils = PAWDATTRIBUTES::PatchedObjects::NodeUtils
	public		Object	WebOTCIndexUtils = PAWDATTRIBUTES::PatchedObjects::WebOTCIndexUtils
	public		Object	Attributes = PAWDATTRIBUTES::PatchedObjects::BusinessWorkspaceWidget::Attributes
	public		Object	ProcessMultiAccept2 = PAWDATTRIBUTES::PatchedObjects::ProcessMultiAccept2
	public		Object	ProcessMultiAccept3 = PAWDATTRIBUTES::PatchedObjects::ProcessMultiAccept3
end
