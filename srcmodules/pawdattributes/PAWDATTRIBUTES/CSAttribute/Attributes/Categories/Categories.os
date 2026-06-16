package PAWDATTRIBUTES::CSAttribute::Attributes::Categories

public object Categories inherits CSNODE::ObjectsWithPrototypes::Objects::Roles::Categories

	override	Boolean	enabled = true
	public		object	currentNode
	/**
	* This method will populate metadata for the current role.
	*
	* @param {ObjRef} self
	*
	* @return {Assoc}
	* @returnFeature {Boolean} ok
	* @returnFeature {String} errMsg
	* @returnFeature {Dynamic} apiError
	*/

	override function Assoc Load(ObjRef self)
		
		PAWDATTRIBUTES::CSAttribute::Attributes::Categories::Categories.currentNode = self.node_ref
		return super.Load(self)
	end
end

