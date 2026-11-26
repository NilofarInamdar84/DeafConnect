
from django.db import models
from django.contrib.auth.models import User


class TrustedContact(models.Model):
    user = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        related_name="trusted_contacts",
    )
    name = models.CharField(max_length=100)
    phone_number = models.CharField(max_length=20)
    relationship = models.CharField(max_length=50, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.name} ({self.user.username})"


class ISLCategory(models.Model):
    name = models.CharField(max_length=100, unique=True)
    description = models.TextField(blank=True)
    icon = models.CharField(max_length=100, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        verbose_name_plural = "ISL categories"

    def __str__(self):
        return self.name


class ISLPhrase(models.Model):
    category = models.ForeignKey(
        ISLCategory,
        on_delete=models.CASCADE,
        related_name="phrases",
    )
    phrase_text = models.CharField(max_length=255)
    description = models.TextField(blank=True)
    media_url = models.URLField(max_length=500, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        constraints = [
            models.UniqueConstraint(
                fields=["category", "phrase_text"],
                name="unique_phrase_per_isl_category",
            )
        ]

    def __str__(self):
        return self.phrase_text


class LearningProgress(models.Model):
    user = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        related_name="isl_learning_progress",
    )
    phrase = models.ForeignKey(
        ISLPhrase,
        on_delete=models.CASCADE,
        related_name="learning_progress",
    )
    completed = models.BooleanField(default=False)
    completed_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        constraints = [
            models.UniqueConstraint(
                fields=["user", "phrase"],
                name="unique_user_phrase_progress",
            )
        ]

    def __str__(self):
        return f"{self.user.username} - {self.phrase.phrase_text}"


class UserPreference(models.Model):
    user = models.OneToOneField(
        User,
        on_delete=models.CASCADE,
        related_name="deafconnect_preferences",
    )
    notifications_enabled = models.BooleanField(default=True)
    camera_preference = models.CharField(
        max_length=20,
        default="front",
    )
    updated_at = models.DateTimeField(auto_now=True)

    def __str__(self):
        return f"Preferences for {self.user.username}"
