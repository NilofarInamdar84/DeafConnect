
from django.contrib import admin
from .models import (
    TrustedContact,
    ISLCategory,
    ISLPhrase,
    LearningProgress,
    UserPreference,
)


@admin.register(TrustedContact)
class TrustedContactAdmin(admin.ModelAdmin):
    list_display = ("name", "phone_number", "relationship", "user")
    search_fields = ("name", "phone_number", "user__username")


@admin.register(ISLCategory)
class ISLCategoryAdmin(admin.ModelAdmin):
    list_display = ("name", "description", "created_at")
    search_fields = ("name",)


@admin.register(ISLPhrase)
class ISLPhraseAdmin(admin.ModelAdmin):
    list_display = ("phrase_text", "category", "created_at")
    list_filter = ("category",)
    search_fields = ("phrase_text", "description")


@admin.register(LearningProgress)
class LearningProgressAdmin(admin.ModelAdmin):
    list_display = ("user", "phrase", "completed", "completed_at")
    list_filter = ("completed",)
    search_fields = ("user__username", "phrase__phrase_text")


@admin.register(UserPreference)
class UserPreferenceAdmin(admin.ModelAdmin):
    list_display = ("user", "notifications_enabled", "camera_preference")
    search_fields = ("user__username",)
