FROM apache/superset:4.1.4

USER root
RUN pip install "duckdb>=0.10.3,<0.11" "duckdb-engine>=0.17.0"
RUN python -c "import duckdb; con=duckdb.connect(); con.execute('INSTALL spatial'); con.execute('LOAD spatial');"
USER superset