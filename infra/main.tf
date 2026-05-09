#Bucket to store website
resource "google_storage_bucket" "website" {
  name     = "fcc-example-website-bucket-fcc-yt"
  location = "US"

  uniform_bucket_level_access = true
}

#Upload html file to bucket
resource "google_storage_bucket_object" "website-index" {
  name   = "index.html"
  bucket = google_storage_bucket.website.name
  source = "../website/index.html"


}

resource "google_storage_bucket_iam_member" "public_read" {
  bucket     = google_storage_bucket.website.name
  role       = "roles/storage.objectViewer"
  member     = "allUsers"
}

# resource "google_storage_bucket_iam_member" "private_read" {
#   bucket = google_storage_bucket.website.name
#   role   = "roles/storage.objectViewer"
#   member = "domain:mchudyon.com"
# }


#Reserve a static IP address for the website
resource "google_compute_global_address" "website-ip" {
  name = "website-lb-ip"
}

data "google_dns_managed_zone" "dns_zone" {
  name = "fcc-gcp-yt-tf"
}

# Add Ip to dns zone
resource "google_dns_record_set" "dns_record" {
  name         = "website.${data.google_dns_managed_zone.dns_zone.dns_name}"
  type         = "A"
  ttl          = 300
  managed_zone = data.google_dns_managed_zone.dns_zone.name
  rrdatas      = [google_compute_global_address.website-ip.address]
}

# add the bucket as a CDN Backend
resource "google_compute_backend_bucket" "website_backend" {
  name        = "website-bucket"
  bucket_name = google_storage_bucket.website.name
  description = "contain files needed for the website"
  enable_cdn  = true
}

# Creating a URL MAP (directing the traffic to the backend bucket)
resource "google_compute_url_map" "website_url_map" {
  name            = "website-url-map"
  default_service = google_compute_backend_bucket.website_backend.self_link

  host_rule {
    hosts        = ["*"]
    path_matcher = "allpaths"
  }

  path_matcher {
    name            = "allpaths"
    default_service = google_compute_backend_bucket.website_backend.self_link
  }
}

#GCP HTTP Proxy
resource "google_compute_target_http_proxy" "website_proxy" {
  name    = "website-target-proxy"
  url_map = google_compute_url_map.website_url_map.self_link
}

#GCP forwarding rule
resource "google_compute_global_forwarding_rule" "website_forwarding_rule" {
  name                  = "website-forwarding-rule"
  load_balancing_scheme = "EXTERNAL"
  target                = google_compute_target_http_proxy.website_proxy.self_link
  ip_address            = google_compute_global_address.website-ip.address
  ip_protocol           = "TCP"
  port_range            = "80"
}
