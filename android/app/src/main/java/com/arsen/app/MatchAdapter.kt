package com.arsen.app

import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.TextView
import androidx.recyclerview.widget.RecyclerView
import com.arsen.app.data.User

class MatchAdapter(
    private val items: List<User>,
    private val onTap: (User) -> Unit
) : RecyclerView.Adapter<MatchAdapter.VH>() {

    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): VH {
        val view = LayoutInflater.from(parent.context).inflate(R.layout.item_user, parent, false)
        return VH(view)
    }

    override fun onBindViewHolder(holder: VH, position: Int) {
        val user = items[position]
        holder.bind(user)
        holder.itemView.setOnClickListener { onTap(user) }
    }

    override fun getItemCount(): Int = items.size

    class VH(view: View) : RecyclerView.ViewHolder(view) {
        private val tvName = view.findViewById<TextView>(R.id.tv_user_name)
        private val tvDetails = view.findViewById<TextView>(R.id.tv_user_details)

        fun bind(user: User) {
            tvName.text = user.displayName.ifEmpty { "Unknown" }
            tvDetails.text = "Age: ${user.age}, ${user.gender}\n${user.bio}"
        }
    }
}
