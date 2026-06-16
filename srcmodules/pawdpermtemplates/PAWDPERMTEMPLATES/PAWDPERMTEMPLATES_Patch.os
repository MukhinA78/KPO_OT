package PAWDPERMTEMPLATES

public object PAWDPERMTEMPLATES_Patch inherits KPOCUSTRT::Patch
	override	String	fDisplay = 'PAWDPERMTEMPLATES'
	override	Boolean	fEnabled = true
	public		Object FAddMembersFDAUSERS = PAWDPERMTEMPLATES::PatchedObjects::FDAUSERS::FAddMembers
	public		Object FAddMembersWEBUSER = PAWDPERMTEMPLATES::PatchedObjects::WEBUSER::FAddMembers
	public		Object SaveGroup = PAWDPERMTEMPLATES::PatchedObjects::WEBUSER::SaveGroup
	public		Object ListUsers = PAWDPERMTEMPLATES::PatchedObjects::WEBUSER::ListUsers
end
