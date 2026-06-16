package KPOTRANSMITTALEXTENSION::PatchedObjects::TASK

public object TaskListUtils inherits TASK::TaskListUtils

		
	override function Assoc GetTaskListInfo(\
			Object		prgCtx,\
			List		IDList,\
			Date		now = UNDEFINED )

		Assoc		retval
		Assoc		tempAssoc
		Assoc		result
		Assoc		ids
		Assoc		taskListInfo
		Integer		id
		Record		rec
		String		errMsg

		Boolean		ok = TRUE
		Object		inboxUtil = $Inbox.InboxUtil
		Integer		pending = inboxUtil.fStatusPending
		Integer		onHold = inboxUtil.fStatusOnHold
		Integer		completed = inboxUtil.fStatusCompleted
		Integer		cancelled = inboxUtil.fStatusCancelled
		Integer		inProcess = inboxUtil.fStatusInProcess
		Integer		issue = inboxUtil.fStatusIssue


		for id in IDList

			ids.( id ) = TRUE

			tempAssoc = Assoc.CreateAssoc()

			tempAssoc.Pending = 0
			tempAssoc.OnHold = 0
			tempAssoc.Completed = 0
			tempAssoc.Late = 0
			tempAssoc.Total = 0
			tempAssoc.Issue = 0
			tempAssoc.InProcess = 0
			tempAssoc.Cancelled = 0

			taskListInfo.( id ) = tempAssoc

		end

		//TL modify query to add transmittal task subtype 
		result = prgCtx.fDbConnect.ExecInClauses(
					 'select OwnerID,Status,DateDue from DTree where ParentID != -1 and (SubType = 206 or SubType = 31402) and %1',
									ids,
									'OwnerID' )

		if !result.OK

			ok = FALSE
			errMsg = result.ErrMsg

		else

			if IsUndefined( now )

				now = CAPI.Now( prgCtx.fDBConnect.fConnection )

			end

			for rec in result.Records

				if ( IsDefined( rec.status ) )

					tempAssoc = taskListInfo.( rec.OwnerID )

					tempAssoc.Total += 1

					if rec.status == pending

						tempAssoc.Pending += 1

					elseif rec.status == inProcess

						tempAssoc.InProcess += 1

					elseif rec.status == issue

						tempAssoc.Issue += 1

					elseif rec.status == onHold

						tempAssoc.OnHold += 1

					elseif rec.status == completed

						tempAssoc.Completed += 1

					elseif rec.status == cancelled

						tempAssoc.Cancelled += 1

					end

					if ( rec.status != -1 ) && IsDefined( rec.DateDue ) && ( rec.DateDue < now )

						tempAssoc.Late += 1

					end

				end

			end

		end

		if IsUndefined( retval.OK )

			retval.OK = ok
			retval.ErrMsg = errMsg
			retval.TaskListInfo = taskListInfo

		end

		return retval

	end

end

