def convert_time(minutes):
    hours = minutes // 60
    remaining_minutes = minutes % 60
    return f"{hours} hrs {remaining_minutes} minutes"

# Example
print(convert_time(130)) # 2 hrs 10 minutes