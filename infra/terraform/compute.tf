# The serverless SQL warehouse is configured to run the SQL job
resource "databricks_sql_endpoint" "serverless_sql_wh" {
  name                      = "Serverless SQL WH"
  cluster_size              = "2X-Small"
  enable_serverless_compute = true
  auto_stop_mins            = 10
}
