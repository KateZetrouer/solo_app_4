# solo_app_4 Description and Storage Method
My app creates a virtual To-Do list where the user can add tasks and check them off as they go. The app utilized shared_preferences to keep track of the different tasks and whether or not they were completed.

# Steps To Run
This app is android compatable and to run it simply use the emulator and call flutter run. Once the app opens type your task in the bottom and click add to add it to the list. Click the checkbox to mark a task as completed. Select the delete button on your task to delete it from the list. Or select the delete button in the top bar to clear all existing tasks from the list.

# Data format
I used a JSON list format to keep track of the different tasks and their completion.

# Edge Case
For missing or corrupted data the app resets to an empty list to avoid crashing. 
To test try to add a task without typing anything and confirm that a new task is not added.

# Loom Link
https://www.loom.com/share/23085ed56f254cedb0b252410c936e99
