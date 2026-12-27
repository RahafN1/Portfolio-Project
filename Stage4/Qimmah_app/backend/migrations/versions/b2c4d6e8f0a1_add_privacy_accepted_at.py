"""add privacy_accepted_at to users and pending_users"""
from alembic import op
import sqlalchemy as sa

revision = 'b2c4d6e8f0a1'
down_revision = 'f7a2d9c4b1e8'
branch_labels = None
depends_on = None


def upgrade():
    # skip columns that were already added by hand
    for table in ('users', 'pending_users'):
        columns = [c['name'] for c in sa.inspect(op.get_bind()).get_columns(table)]
        if 'privacy_accepted_at' not in columns:
            op.add_column(table, sa.Column('privacy_accepted_at', sa.DateTime(), nullable=True))


def downgrade():
    for table in ('users', 'pending_users'):
        op.drop_column(table, 'privacy_accepted_at')
