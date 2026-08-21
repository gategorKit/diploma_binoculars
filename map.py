import requests
import time
import hashlib
import os

def get_osm_map(lat, lon, zoom, width=200, height=200):
    API_KEY = "10a81f2f277e4320acdb02993ece6702"
    unique_key = hashlib.md5(f"{lat}_{lon}_{zoom}".encode()).hexdigest()[:8]
    filename = f"map_{zoom}_{unique_key}.png"

    if os.path.exists(filename):
        print(f"Используем кэшированную карту: {filename}")
        return filename

    url = (
        f"https://maps.geoapify.com/v1/staticmap?"
        f"style=osm-bright&width={width}&height={height}&"
        f"center=lonlat:{lon},{lat}&zoom={zoom}&apiKey={API_KEY}&"
        f"marker=lonlat:{lon},{lat};type:material;color:red;size:large"
    )

    try:
        response = requests.get(url, stream=True, timeout=10)
        response.raise_for_status()
    except requests.RequestException as e:
        print(f"Ошибка загрузки карты: {e}")
        return None

    try:
        with open(filename, "wb") as file:
            for chunk in response.iter_content(1024):
                file.write(chunk)
        if os.path.exists(filename) and os.path.getsize(filename) > 0:
            return filename
        print(f"Ошибка: файл {filename} не создан или пустой")
        return None
    except OSError as e:
        print(f"Ошибка записи файла {filename}: {e}")
        return None
