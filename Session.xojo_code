#tag Class
Protected Class Session
Inherits WebSession
#tag Session
  interruptmessage=We are having trouble communicating with the server. Please wait a moment while we attempt to reconnect.
  disconnectmessage=You have been disconnected from this application.
  confirmmessage=
  AllowTabOrderWrap=True
  ColorMode=0
  SendEventsInBatches=True
  LazyLoadDependencies=True
#tag EndSession
	#tag Event
		Sub Opening()
		  // Replace the demo measurement ID with your GA4 or GTM ID.
		  Analytics = New GoogleAnalytics(Me, "G-XXXXXXXXXX")
		End Sub
	#tag EndEvent

	#tag Property, Flags = &h0
		Analytics As GoogleAnalytics
	#tag EndProperty

End Class
#tag EndClass
