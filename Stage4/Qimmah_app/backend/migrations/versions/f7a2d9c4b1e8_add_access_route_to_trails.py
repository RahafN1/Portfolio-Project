"""add access route to trails"""
from alembic import op
import sqlalchemy as sa

revision = 'f7a2d9c4b1e8'
down_revision = 'e5b8c1a9d3f6'
branch_labels = None
depends_on = None


def upgrade():
    # skip the column if it was already added by hand
    existing = [c['name'] for c in sa.inspect(op.get_bind()).get_columns('trails')]
    if 'accessRoute' not in existing:
        op.add_column('trails', sa.Column('accessRoute', sa.JSON(), nullable=True))


def downgrade():
    op.drop_column('trails', 'accessRoute')
