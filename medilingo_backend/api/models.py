from django.db import models
from django.contrib.auth.models import User 
class Report(models.Model):
    user = models.ForeignKey(User, on_delete=models.CASCADE)
    # Stores the full JSON analysis from Gemini
    analysis_data = models.JSONField() 
    # Automatically records the date and time when the report is saved
    analysis_date = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"Report for {self.user.username} from {self.analysis_date.strftime('%Y-%m-%d')}"
# In api/views.py

