# Gestión de Carreras de Drones

## Instrucciones de Instalación y Ejecución

Esta aplicación está desarrollada en Flutter y consume una API RESTful alojada en MockAPI. Su diseño se caracteriza por mantener toda la información y formularios (CRUD) en una vista estática y fija, utilizando paginación para eliminar por completo la necesidad de desplazamientos (scroll) verticales u horizontales.

### Endpoints de la API (MockAPI)
El proyecto está configurado para consumir los siguientes servicios en la nube:
* **Circuitos:** `https://6a63a5f9b30b52361e1a8a72.mockapi.io/circuitos`
* **Drones:** `https://6a63a5f9b30b52361e1a8a72.mockapi.io/drones`

Sigue estos pasos en tu terminal para obtener una copia local, instalar los paquetes de red y probar la aplicación:

### 1. Clonar el repositorio
   git clone https://github.com/Aaron-Imba/drone_recing_app.git

### 2. Ingresar al directorio del proyecto
   cd drone_recing_app

### 3. Instalar la dependencia HTTP y descargar paquetes
   flutter pub add http
   flutter pub get

### 4. Ejecutar la aplicación
Asegúrate de tener un emulador abierto o un dispositivo conectado por USB antes de lanzar este comando.
   flutter run
