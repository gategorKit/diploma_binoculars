import serial
import serial.tools.list_ports
import time
import threading
import queue
from pynmeaGPS import NMEAReader

def is_nmea_sentence(data):
    return data.startswith('$') and ',' in data and '*' in data

def is_hex_string(data):
    return all(c in '0123456789ABCDEFabcdef' for c in data)

def identify_ports():
    ports = [port.device for port in serial.tools.list_ports.comports()]
    GPS_baud = 115200
    arduino_baud = 230400
    GPS_port = None
    arduino_port = None

    for port in ports:
        ser = None
        try:
            ser = serial.Serial(port, GPS_baud, timeout=1)
            time.sleep(0.1)
            data = ser.readline().decode('utf-8', errors='ignore')
            if is_nmea_sentence(data):
                GPS_port = port
                break
        except serial.SerialException:
            pass
        finally:
            if ser and ser.is_open:
                ser.close()

    for port in ports:
        ser = None
        try:
            ser = serial.Serial(port, arduino_baud, timeout=1)
            time.sleep(0.1)
            data = ser.readline().decode('utf-8', errors='ignore')
            if is_hex_string(data):
                arduino_port = port
                break
        except serial.SerialException:
            pass
        finally:
            if ser and ser.is_open:
                ser.close()

    return GPS_port, arduino_port

def parse_nmea(nmea_sentence):
    try:
        coord = NMEAReader.parse(nmea_sentence, validate=0)
        lat = coord.lat
        lon = coord.lon
        return lat, lon
    except Exception:
        return None, None

def read_GPS(GPS_port, GPS_queue):
    try:
        with serial.Serial(GPS_port, 115200, timeout=0.1) as GPS_data:
            GPS_packet = GPS_data.readline().decode('utf-8', errors='ignore').strip()
            latitude, longitude = parse_nmea(GPS_packet)
            if latitude is not None and longitude is not None:
                GPS_queue.put((latitude, longitude))
    except serial.SerialException as e:
        print(f"Ошибка GPS: {e}")

def read_arduino(arduino_port, arduino_queue):
    try:
        with serial.Serial(arduino_port, 74880, timeout=1) as arduino_data:
            arduino_packet = arduino_data.readline().decode('utf-8', errors='ignore').strip()
            if is_hex_string(arduino_packet):
                try:
                    decoded_string = bytes.fromhex(arduino_packet).decode('utf-8')
                    split_data = decoded_string.split(";")
                    if split_data[0] != "15" or split_data[-1] != "255":
                        return
                    split_data.pop(0)
                    split_data.pop(-1)
                    arduino_queue.put(split_data)
                except ValueError:
                    return
    except serial.SerialException as e:
        print(f"Ошибка Arduino: {e}")

def get_data(GPS_port, arduino_port):
    GPS_queue = queue.Queue()
    arduino_queue = queue.Queue()

    GPS_thread = threading.Thread(target=read_GPS, args=(GPS_port, GPS_queue))
    arduino_thread = threading.Thread(target=read_arduino, args=(arduino_port, arduino_queue))

    GPS_thread.start()
    arduino_thread.start()
    GPS_thread.join()
    arduino_thread.join()

    arduino_data = arduino_queue.get() if not arduino_queue.empty() else []
    GPS_data = GPS_queue.get() if not GPS_queue.empty() else (None, None)

    arduino_data.append(GPS_data[0])
    arduino_data.append(GPS_data[1])
    return arduino_data


