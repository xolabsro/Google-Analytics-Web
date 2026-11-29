# Google Analytics for Xojo Web

Track page views and custom events in a Xojo Web app with one class. Page views work even when switching pages leaves the browser URL unchanged.

## Set up a session

1. Open the demo project in Xojo and copy the `GoogleAnalytics` class into your web project.
2. Add a public property named `Analytics` of type `GoogleAnalytics` to your `Session` class.
3. In `Session.Opening`, create the instance using your GA4 measurement ID. Replace the placeholder below with your own ID.

```xojo
Analytics = New GoogleAnalytics(Me, "G-XXXXXXXXXX")
```

For Google Tag Manager, pass your `GTM-…` container ID in the same constructor. The Google script loads on the first page view or custom event. If your app requires consent, call the tracking methods once your app has permission.

## Track a page view

Add this line to each page's `Shown` event:

```xojo
Session.Analytics.TrackPageView(Me)
```

In the demo, `WebPage1` reports the path `/WebPage1` and the title `Analytics Demo`. To choose the path and title yourself, use this form instead:

```xojo
Session.Analytics.TrackPageView("/customers", "Customers")
```

Consecutive calls for the same path count once. Returning to that path after visiting another tracked page counts as a new view.

## Track a custom event

If your app exports reports, you can track a successful PDF export with this call:

```xojo
Var details As New JSONItem
details.Value("file_format") = "pdf"
Session.Analytics.TrackEvent("report_exported", details)
```

Parameters are optional. For an event without extra details, use `Session.Analytics.TrackEvent("help_opened")`. Event names must start with a lowercase letter, contain only lowercase letters, digits, or underscores, and be at most 40 characters long.

With GTM, configure your container to forward the data-layer events to GA4. A page view produces `rt_page_view` with `rt_page_location`, `rt_page_title`, and `rt_page_referrer`. For custom events, the class adds `rt_` to the name you pass to `TrackEvent` and puts the parameters in `rt_event_parameters`.
