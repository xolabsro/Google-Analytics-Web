#tag Class
Protected Class GoogleAnalytics
	#tag CompatibilityFlags = API2Only and ( (TargetWeb and (Target32Bit or Target64Bit)) )
	#tag Method, Flags = &h0
		Sub Constructor(owner As WebSession, analyticsID As String)
		  If Not kAnalyticsEnabled Or owner Is Nil Then Return
		  #If DebugBuild Then
		    If Not kAllowDebug Then Return
		  #EndIf
		  Var id As String = analyticsID.Trim
		  Var matcher As New RegEx
		  matcher.SearchPattern = "^(G|GTM)-[A-Z0-9]+$"
		  If matcher.Search(id) Is Nil Then Return
		  If id.BeginsWith("GTM-") Then
		    mProvider = "gtm"
		    mContainerID = id
		  Else
		    mProvider = "gtag"
		    mMeasurementID = id
		  End If
		  mOwner = New WeakRef(owner)
		  If mRuntimeFile Is Nil Then
		    Var runtimeFile As New WebFile
		    runtimeFile.Session = Nil
		    Var scriptBytes As MemoryBlock = kBrowserRuntime
		    Var scriptHash As String = EncodeHex(Crypto.SHA2_256(scriptBytes)).Lowercase
		    runtimeFile.FileName = "analytics." + scriptHash + ".js"
		    runtimeFile.MIMEType = "text/javascript"
		    runtimeFile.ForceDownload = False
		    runtimeFile.Data = scriptBytes
		    mRuntimeFile = runtimeFile
		  End If
		  Var scriptURL As New JSONItem
		  scriptURL.Value("url") = mRuntimeFile.URL
		  owner.ExecuteJavaScript(kLoadRuntime + "(" + scriptURL.ToString.ReplaceAll("<", "\u003c") + ");")
		  Var payload As New JSONItem
		  payload.Value("action") = "initialize"
		  payload.Value("id") = id
		  payload.Value("provider") = mProvider
		  payload.Value("debug_mode") = DebugBuild
		  Dispatch(payload)
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21
		Private Sub Dispatch(payload As JSONItem)
		  Var owner As WebSession = WebSession(mOwner.Value)
		  If owner Is Nil Then Return
		  owner.ExecuteJavaScript("window.rtAnalyticsReceive(" + payload.ToString.ReplaceAll("<", "\u003c") + ");")
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Function Enabled() As Boolean
		  Return mOwner <> Nil
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub TrackEvent(eventName As String, parameters As JSONItem = Nil)
		  If Not Enabled Then Return
		  Var matcher As New RegEx
		  matcher.SearchPattern = "^[a-z][a-z0-9_]{0,39}$"
		  If matcher.Search(eventName) Is Nil Then Return
		  Var payload As New JSONItem
		  payload.Value("action") = "event"
		  payload.Value("name") = eventName
		  If parameters Is Nil Then parameters = New JSONItem
		  payload.Value("parameters") = parameters
		  Dispatch(payload)
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub TrackPageView(pagePath As String, pageTitle As String)
		  If Not Enabled Then Return
		  // Only canonical paths are sent; filters and free-form search values stay out of Analytics.
		  If Not pagePath.BeginsWith("/") Or pagePath.BeginsWith("//") Then Return
		  Var payload As New JSONItem
		  payload.Value("action") = "page"
		  payload.Value("path") = pagePath.NthField("?", 1).NthField("#", 1)
		  payload.Value("title") = pageTitle
		  Dispatch(payload)
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub TrackPageView(page As WebPage)
		  If page Is Nil Then Return
		  Var pageType As Introspection.TypeInfo = Introspection.GetType(page)
		  Var pageTitle As String = page.Title.Trim
		  If pageTitle = "" Then pageTitle = pageType.Name
		  TrackPageView("/" + pageType.Name, pageTitle)
		End Sub
	#tag EndMethod


	#tag ComputedProperty, Flags = &h0
		#tag Getter
			Get
			  Return mContainerID
			End Get
		#tag EndGetter
		ContainerID As String
	#tag EndComputedProperty

	#tag Property, Flags = &h21
		Private mContainerID As String
	#tag EndProperty

	#tag ComputedProperty, Flags = &h0
		#tag Getter
			Get
			  Return mMeasurementID
			End Get
		#tag EndGetter
		MeasurementID As String
	#tag EndComputedProperty

	#tag Property, Flags = &h21
		Private mMeasurementID As String
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mOwner As WeakRef
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mProvider As String
	#tag EndProperty

	#tag Property, Flags = &h21
		Private Shared mRuntimeFile As WebFile
	#tag EndProperty

	#tag ComputedProperty, Flags = &h0
		#tag Getter
			Get
			  Return mProvider
			End Get
		#tag EndGetter
		Provider As String
	#tag EndComputedProperty


	#tag Constant, Name = kAllowDebug, Type = Boolean, Dynamic = False, Default = \"True", Scope = Public
	#tag EndConstant

	#tag Constant, Name = kAnalyticsEnabled, Type = Boolean, Dynamic = False, Default = \"True", Scope = Public
	#tag EndConstant

	#tag Constant, Name = kBrowserRuntime, Type = String, Dynamic = False, Default = \"(() \x3D> {\n  if (window.rtAnalytics) return;\n  let config\x2C loaded \x3D false\x2C lastPath \x3D \'\';\n  function cleanReferrer() {\n    try {\n      const url \x3D new URL(document.referrer);\n      if (url.protocol \x3D\x3D\x3D \'https:\' || url.protocol \x3D\x3D\x3D \'http:\') return url.origin + url.pathname;\n    } catch {}\n    return \'\';\n  }\n  function load(page) {\n    if (loaded) return;\n    loaded \x3D true;\n    window.dataLayer \x3D window.dataLayer || [];\n    window.gtag \x3D window.gtag || function() { window.dataLayer.push(arguments); };\n    const settings \x3D {send_page_view: false\x2C allow_google_signals: false\x2C allow_ad_personalization_signals: false\x2C\n      debug_mode: config.debug_mode\x2C page_location: window.location.origin + (page \? page.path : window.location.pathname)\x2C\n      page_title: page \? page.title : document.title\x2C page_referrer: cleanReferrer()};\n    window.gtag(\'set\'\x2C settings);\n    window.gtag(\'js\'\x2C new Date());\n    const script \x3D document.createElement(\'script\');\n    script.async \x3D true;\n    if (config.provider \x3D\x3D\x3D \'gtm\') {\n      window.dataLayer.push({\'gtm.start\': Date.now()\x2C event: \'gtm.js\'});\n      script.src \x3D \'https://www.googletagmanager.com/gtm.js\?id\x3D\' + encodeURIComponent(config.id);\n    } else {\n      window.gtag(\'config\'\x2C config.id\x2C Object.assign({cookie_domain: \'none\'}\x2C settings));\n      script.src \x3D \'https://www.googletagmanager.com/gtag/js\?id\x3D\' + encodeURIComponent(config.id);\n    }\n    document.head.appendChild(script);\n  }\n  window.rtAnalytics \x3D {receive(p) {\n    if (p.action \x3D\x3D\x3D \'initialize\') { config \x3D p; return; }\n    if (!config) return;\n    if (p.action \x3D\x3D\x3D \'page\') {\n      if (lastPath \x3D\x3D\x3D p.path) return;\n      load(p);\n      const params \x3D {page_location: window.location.origin + p.path\x2C page_title: p.title\x2C\n        page_referrer: lastPath \? window.location.origin + lastPath : cleanReferrer()};\n      window.gtag(\'set\'\x2C params);\n      if (config.provider \x3D\x3D\x3D \'gtm\') {\n        window.dataLayer.push({event: \'rt_page_view\'\x2C rt_page_location: params.page_location\x2C rt_page_title: p.title\x2C\n          rt_page_referrer: params.page_referrer\x2C rt_debug_mode: config.debug_mode});\n      } else {\n        window.gtag(\'event\'\x2C \'page_view\'\x2C Object.assign({send_to: config.id}\x2C params));\n      }\n      lastPath \x3D p.path;\n    } else if (p.action \x3D\x3D\x3D \'event\') {\n      load(null);\n      if (config.provider \x3D\x3D\x3D \'gtm\') window.dataLayer.push({event: \'rt_\' + p.name\x2C rt_event_parameters: p.parameters});\n      else window.gtag(\'event\'\x2C p.name\x2C Object.assign({}\x2C p.parameters\x2C {send_to: config.id}));\n    }\n  }};\n})();", Scope = Private
	#tag EndConstant

	#tag Constant, Name = kLoadRuntime, Type = String, Dynamic = False, Default = \"(function(asset) {\n  if (window.rtAnalyticsReceive) return;\n  const pending \x3D [];\n  window.rtAnalyticsReceive \x3D message \x3D> pending.push(message);\n  const script \x3D document.createElement(\'script\');\n  script.onload \x3D () \x3D> {\n    window.rtAnalyticsReceive \x3D window.rtAnalytics.receive;\n    pending.forEach(window.rtAnalyticsReceive);\n    pending.length \x3D 0;\n  };\n  script.onerror \x3D () \x3D> {\n    pending.length \x3D 0;\n    window.rtAnalyticsReceive \x3D () \x3D> {};\n    console.warn(\'Analytics runtime could not be loaded.\');\n  };\n  script.src \x3D asset.url;\n  document.head.appendChild(script);\n})", Scope = Private
	#tag EndConstant


	#tag ViewBehavior
		#tag ViewProperty
			Name="Name"
			Visible=true
			Group="ID"
			InitialValue=""
			Type="String"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Index"
			Visible=true
			Group="ID"
			InitialValue="-2147483648"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Super"
			Visible=true
			Group="ID"
			InitialValue=""
			Type="String"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Left"
			Visible=true
			Group="Position"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Top"
			Visible=true
			Group="Position"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Provider"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="MeasurementID"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ContainerID"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
