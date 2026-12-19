# Pet photos

### PHOTO-001: The details sheet shows the Pet's photo
Status: active
Migration: same
Source: src/modules/pets/ui/PetProfileModal.tsx

The details sheet shows the Pet's photo with "Change photo", or a camera placeholder with "Add photo", above the name.

### PHOTO-002: A photo is picked from the library without permission
Status: active
Migration: changed
Source: src/modules/pets/media/pickPetPhoto.ts

Tapping the photo opens the system photo picker, with no library permission prompt.
Note: the reference asks for access and has a "Photo access needed" alert.

### PHOTO-003: Cancelling the picker changes nothing
Status: active
Migration: same
Source: src/modules/pets/media/pickPetPhoto.ts

Closing the photo picker without choosing leaves the sheet as it was.

### PHOTO-004: A picked photo is framed by the Member
Status: active
Migration: changed
Source: decision
Note: the Expo app used the system crop, which also zooms.

A picked photo opens in a sheet under a rounded square as wide as its shorter side, which the Member moves, without zooming, before choosing it; the details sheet then shows it exactly as it will be stored.

### PHOTO-005: A photo that can't be read is reported
Status: active
Migration: same
Source: src/modules/pets/media/pickPetPhoto.ts

A picked photo that can't be read shows "Photo not selected" with "The photo library could not be opened. Please try again." and leaves the sheet as it was.

### PHOTO-006: Only the last picked photo is saved
Status: active
Migration: same
Source: src/modules/pets/profile/usePetProfileForm.ts

Picking another photo before saving replaces the earlier pick.

### PHOTO-007: Cancel discards a picked photo
Status: active
Migration: same
Source: src/modules/pets/profile/usePetProfileForm.ts

Cancel or swiping the sheet down discards a picked photo, and reopening the sheet shows the stored one.

### PHOTO-008: A photo is stored as a 512px square JPEG
Status: active
Migration: same
Source: src/modules/pets/media/preparePetPhotoUpload.ts

A stored photo is a JPEG of the square the Member chose, scaled down to 512px on its side.

### PHOTO-009: A small photo is never scaled up
Status: active
Migration: same
Source: src/modules/pets/media/preparePetPhotoUpload.ts

A chosen square under 512px on its side is stored at that size.

### PHOTO-010: A stored photo carries no location
Status: active
Migration: new
Source: decision

A stored photo carries no location or camera metadata from the original.

### PHOTO-011: Each new photo gets its own file
Status: active
Migration: same
Source: src/modules/pets/persistence/petPhotoStore.ts

Every new photo is stored as a new file in its Pet's folder, never overwriting another, so both apps can read it.

### PHOTO-012: A Pet and its photo save from one tap
Status: active
Migration: same
Source: src/modules/pets/profile/savePetProfile.ts

"Add" or "Save" stores the Pet's details first, then its picked photo.

### PHOTO-013: A failed details save uploads no photo
Status: active
Migration: same
Source: src/modules/pets/profile/savePetProfile.ts

When the Pet's details can't be saved, no photo is uploaded.

### PHOTO-014: A photo that fails alone doesn't block the Pet
Status: active
Migration: same
Source: src/modules/pets/profile/savePetProfile.ts

When the Pet saves but its photo doesn't, the sheet closes and shows "Photo not saved" with "‹name› was saved, but the photo could not be uploaded. Edit the pet to try again."

### PHOTO-015: Saving without a new photo keeps the stored one
Status: active
Migration: same
Source: src/modules/pets/profile/savePetProfile.ts

Saving a Pet's details without picking a photo keeps its stored photo.

### PHOTO-016: A Pet never points to a missing photo
Status: active
Migration: same
Source: src/modules/pets/profile/savePetProfile.ts

When a new photo uploads but the Pet can't be pointed to it, the Pet keeps its previous photo and the new file is deleted.

### PHOTO-017: A replaced photo's file is deleted
Status: active
Migration: same
Source: src/modules/pets/profile/savePetProfile.ts

Once a Pet points to its new photo, the file it replaced is deleted.

### PHOTO-018: A photo saves even when its old file stays
Status: active
Migration: same
Source: src/modules/pets/profile/savePetProfile.ts

A new photo is saved even when the file it replaces can't be deleted.

### PHOTO-019: Selector cards show the Pet's photo
Status: active
Migration: same
Source: src/modules/pets/ui/PetAvatar.tsx

Each selector card shows its Pet's photo, or the paw when it has none.

### PHOTO-020: A just-saved photo shows without a download
Status: active
Migration: same
Source: src/modules/pets/media/petPhotoCache.ts

A Pet just saved with a new photo shows it straight away, without downloading it.

### PHOTO-021: A photo is downloaded once per device
Status: active
Migration: same
Source: src/modules/pets/media/petPhotoCache.ts

A photo shown once on this device shows again, including after a relaunch, without downloading it.

### PHOTO-022: A changed photo shows on the next load
Status: active
Migration: same
Source: src/modules/pets/media/petPhotoCache.ts

A photo changed on another device shows the next time the Pets load.

### PHOTO-023: A photo that can't be fetched shows the paw
Status: active
Migration: same
Source: src/modules/pets/media/petPhotoCache.ts

A Pet whose photo can't be fetched shows the paw with no error, and the next load tries again.

### PHOTO-024: Signing out clears photos from the device
Status: dropped
Reason: Pet photos stay on the device after signing out: an Account only ever asks for its own Household's photos, and iOS empties Caches when it needs room.
Migration: same
Source: src/modules/pets/state/PetsProvider.tsx

Signing out removes the Pets' photos from the device, and a failed sign-out keeps them.

### PHOTO-025: Photos are read with the Pet's name
Status: active
Migration: same
Source: src/modules/pets/ui/PetAvatar.tsx

VoiceOver reads a Pet's photo as "‹name› photo" and the paw as "‹name› avatar".

### PHOTO-026: Members manage their Household's Pet photos
Status: active
Migration: same
Source: supabase/migrations

A Member can read, upload, replace and delete photos only in the folders of their Household's Pets.

### PHOTO-027: Outsiders can't reach a Household's Pet photos
Status: active
Migration: same
Source: supabase/migrations

A Member of another Household can't read, upload, replace or delete a Household's Pet photos.

### PHOTO-028: Signed-out people can't reach any Pet photo
Status: active
Migration: same
Source: supabase/migrations

A signed-out person can't read, upload, replace or delete any Pet photo.

### PHOTO-029: Photos keep showing while the app stays open
Status: active
Migration: same
Source: src/modules/pets/state/PetsProvider.tsx

A Pet's photo keeps showing when the app stays open for more than an hour.

### PHOTO-030: Photo links that fail are retried a minute later
Status: dropped
Reason: iOS downloads photos with the Session; there are no links to refetch, and PHOTO-023 covers a failed fetch.
Migration: same
Source: src/modules/pets/state/PetsProvider.tsx

When the photos' links can't be fetched, the Pets show without them and the app tries again a minute later, without a reload.

### PHOTO-031: A photo link works for an hour at most
Status: dropped
Reason: iOS downloads photos with the Session; it creates no links that could expire.
Migration: same
Source: src/modules/pets/persistence/petPhotoStore.ts

A link the app gets to show a photo opens it for at most an hour.

### PHOTO-032: A photo that can't be prepared is reported when picked
Status: dropped
Reason: Duplicate of PHOTO-005: a photo that can't be prepared is one that can't be read.
Migration: changed
Source: src/modules/pets/profile/savePetProfile.ts
Note: the reference converts the photo when saving, and then saves neither the Pet nor its photo and shows "Pet not added" or "Pet not updated".

A picked photo that can't be converted for storing shows "Photo not selected" and leaves the sheet as it was.

### PHOTO-033: An ended Session clears photos too
Status: dropped
Reason: Pet photos stay on the device after a Session ends, as after signing out (PHOTO-024): an Account only ever asks for its own Household's photos, and iOS empties Caches when it needs room.
Migration: same
Source: src/modules/pets/state/PetsProvider.tsx

When a Session ends without signing out, such as one that can't refresh, the Pets' photos are removed from the device.

### PHOTO-034: The photo store takes only images up to 5 MB
Status: active
Migration: same
Source: supabase/migrations

The server refuses a photo file over 5 MB, or one that isn't a JPEG, PNG, WebP or HEIC image.

### PHOTO-035: Cancelling the framing changes nothing
Status: active
Migration: new
Source: decision

Cancelling or swiping down the framing sheet leaves the details sheet showing the photo it showed before the pick.

### PHOTO-036: VoiceOver moves the photo in steps
Status: active
Migration: new
Source: decision

With VoiceOver, swiping up or down on the photo being framed moves it a tenth of the way along its longer side and reads where it now is.
