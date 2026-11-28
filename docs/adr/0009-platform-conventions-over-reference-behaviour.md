# Platform conventions over reference behaviour

The Expo app defines what each client does (ADR 0001), but some of its rules
only make sense in a cross-platform app. Examples are resetting the Appearance
to System at every launch, and clearing cached Pet photos on sign-out. Where a
reference behaviour clashes with how apps on the platform behave, the client
follows the platform. The requirement is rewritten as `Migration: changed`,
once the developer confirms it. The cost is that the clients drift from the
reference in those places, so each drift is recorded in its requirement.
