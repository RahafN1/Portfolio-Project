"""add access point to trails"""
from alembic import op
import sqlalchemy as sa

revision = 'e5b8c1a9d3f6'
down_revision = 'a7c3e9f1b2d4'
branch_labels = None
depends_on = None


def _columns():
    return [c['name'] for c in sa.inspect(op.get_bind()).get_columns('trails')]


def upgrade():
    # skip columns that were already added by hand
    existing = _columns()
    if 'accessLatitude' not in existing:
        op.add_column('trails', sa.Column('accessLatitude', sa.Numeric(10, 8), nullable=True))
    if 'accessLongitude' not in existing:
        op.add_column('trails', sa.Column('accessLongitude', sa.Numeric(11, 8), nullable=True))


def downgrade():
    op.drop_column('trails', 'accessLongitude')
    op.drop_column('trails', 'accessLatitude')
