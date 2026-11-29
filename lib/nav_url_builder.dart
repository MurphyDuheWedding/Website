String buildGoogleMapsUrl(String address) {
  return Uri.https('www.google.com', '/maps/dir/', {
    'api': '1',
    'destination': address,
    'travelmode': 'driving',
    'dir_action': 'navigate',
  }).toString();
}