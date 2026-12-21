# Feature Breakdown

| # | Feature | Domain (lib/features/…/domain) | Presentation | Tests |
|---|---|---|---|---|
| 1 | Engine aggregate, events, hints, ids | `core/engine` | – | all |
| 2 | Guests & reservations | `guests` – GuestManager, ReservationManager | queue rail, character rig | guest_lifecycle |
| 3 | Reception & check-in/out | `reception` – ReceptionService, CheckoutService, RoomAssignmentService | LobbyScreen, BookingCard, RoomBoard, key drag | guest_lifecycle |
| 4 | Rooms | `rooms` – RoomStateManager, RoomAvailabilityValidator, RoomInspectionService | FloorsScreen (corridor + elevator), RoomScreen | room_state |
| 5 | Housekeeping | `housekeeping` – HousekeepingService | RoomCleaningView | housekeeping |
| 6 | Luggage | `luggage` – LuggageService | LuggageScreen | luggage |
| 7 | Room service | `room_service` – RoomServiceManager | RoomServiceScreen | services |
| 8 | Restaurant | `restaurant` – RestaurantService, recipes | RestaurantScreen, CookingPanel | services |
| 9 | Facilities | `facilities` – FacilityChoreService + Pool/Spa/Playroom/Garden/Event services | FacilityScreen + themed painters | services |
| 10 | Laundry | `laundry` – LaundryService | LaundryScreen | services |
| 11 | Maintenance | `maintenance` – MaintenanceService | WorkshopScreen | services |
| 12 | Staff | `staff` – StaffManager | StaffScreen | services |
| 13 | Tasks | `tasks` – HotelTaskManager | task rail | tasks |
| 14 | Missions | `missions` – catalogue, HotelMissionManager | MissionsScreen, mission panel, banners | catalogue, bot |
| 15 | Progression & rewards | `progression` – HotelProgressManager, RewardManager, HotelUpgradeManager, HotelExpansionManager | UpgradesScreen, PropertiesScreen | progression |
| 16 | Decoration | `decoration` – RoomDecorationService, catalogue | MakeoverScreen, DecorLayer | services |
| 17 | Persistence | `core/storage` – SaveGameManager | – | persistence |
| 18 | Audio | `core/audio` – AudioManager | settings toggles | – |
| 19 | Modes | – | Home, Map, Roleplay, Makeover, Story, Challenge | screens |
| 20 | Settings & parental gate | `settings` | SettingsScreen, ParentalGate | screens |
