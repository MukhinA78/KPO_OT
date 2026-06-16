package KPODICTIONARIES

public object Globals inherits KERNEL::Globals
	
	public 	object  Logger
	public	Object	GlobalFuncs = KPODICTIONARIES::Utils::GlobalFuncs
	public	Object	Utils = KPODICTIONARIES::Utils::Utils
	public	Object	ImportUtils = KPODICTIONARIES::Utils::ImportUtils
	public	Object	CSUIUItils = KPODICTIONARIES::Utils::CSUIUItils
	public	Object	ChangeSchemaUtils = KPODICTIONARIES::Utils::ChangeSchemaUtils
	public	Object	MultyUtils = KPODICTIONARIES::Utils::MultyUtils
	public	Object	CascadeUtils = KPODICTIONARIES::Utils::CascadeUtils
	public	Object	RecordsSubSystem	= KPODICTIONARIES::SubSystems::RecordsSubSystem::RecordsSubSystem
end
