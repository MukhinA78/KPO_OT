package KPOPOSTPREAWARD::LLNode

public Object PostAwardFeedBack inherits KPOPOSTPREAWARD::LLNode::LLNode
	
	override	Dynamic	fSubType = 800100
	override	Boolean	fEnabled = true
	override	Boolean	fContainer = true
	override	String	fName = "Post-Award Feedback"
	override	List	fApplTypes = { 800100, 0 }

end
